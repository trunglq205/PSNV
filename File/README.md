/* ============================================================================
   XOÁ SẠCH — Tái gia công (TNTX) + Stop Shipment
   ----------------------------------------------------------------------------
   Xoá BAY HẾT: phiếu, sổ serial, luồng back, pallet tái gia công, lịch sử kho
   của chúng, và gỡ cờ stop trên mọi pallet.

   MỘT CÔNG TẮC DUY NHẤT
       @WhatIf = 1  (mặc định)  chỉ IN RA sẽ xoá gì
       @WhatIf = 0              xoá thật

   Giữ lại @WhatIf không phải vì rụt rè: chạy nhầm DB là không lấy lại được, và
   10/12 một lệnh RESTORE … WITH REPLACE đã xoá sạch DB DEV một lần rồi. Chạy
   lần đầu để NHÌN con số, rồi đặt 0.

   ⚠ PHẢI DỌN CẢ CHỖ TRỎ VÀO PALLET
   Chín bảng đang trỏ vào wms.pallets. Cứ DELETE thẳng là nổ khoá ngoại và
   rollback cả mẻ, nên script dọn theo đúng kiểu của từng cột:

     SET NULL (cột cho phép NULL — giữ dòng, chỉ bỏ mối nối)
       inv.inventory_count_lines.lot_id · inv.inventory_move_lines.lot_id
       qc.ng_inspections.lot_id · qc.ng_inspection_items.pallet_id
       stw.stowage_pallets.wms_pallet_id
       trip.pallet_lists.bottom_pallet_id / top_pallet_id
       trip.shipment_trip_photos.pallet_id

     XOÁ DÒNG (cột NOT NULL — không bỏ mối nối được)
       si.shipment_instruction_pallets  (kèm si.shipment_instruction_boxes con)
       trip.pallet_list_lines

   Nghĩa là: phiếu kiểm kê / phiếu NG / kế hoạch xếp hàng / chuyến xe VẪN CÒN,
   chỉ mất mối nối tới pallet đã xoá. Riêng dòng phân bổ pallet trong chỉ thị
   xuất và dòng pallet trong danh sách xếp thì mất hẳn — chúng là dòng NÓI VỀ
   đúng pallet đó, không còn nghĩa gì khi pallet không còn.

   TRÌNH TỰ không đảo được: con trước cha. Riêng
   wms.return_instruction_serials còn một lý do nữa — ux_ris_serial_open lọc
   `is_deleted = 0 AND status <> N'shipped'`, nên serial còn sống dưới một phiếu
   đã mất là bị KHOÁ VĨNH VIỄN. Ở đây xoá cứng đúng thứ tự nên không dính, nhưng
   đừng sửa script sang xoá mềm.

   Chốt _DEV CỨNG. Một transaction, TRY/CATCH, ROLLBACK + THROW.
   Bảng của đợt 1 bọc IF EXISTS nên chạy được dù CHƯA chạy
   fa_flow_schema_buoc2_6.sql.
   ========================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @db sysname = DB_NAME();
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG LAI: dang o [%s]. Script nay CHI chay tren DB co duoi _DEV.',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

DECLARE @WhatIf bit = 1;   /* <<< ĐẶT 0 ĐỂ XOÁ THẬT */

PRINT N'=== DB: ' + DB_NAME() + N' | WhatIf = ' + CAST(@WhatIf AS nvarchar(1)) + N' ===';
PRINT N'';

BEGIN TRY
BEGIN TRANSACTION;

/* ========================================================================== */
/* 0. ĐẾM TRƯỚC                                                              */
/* ========================================================================== */
PRINT N'--- 0. Truoc khi xoa ---';
SELECT N'wms.return_instructions' AS [bang], COUNT(*) AS [so_dong] FROM wms.return_instructions
UNION ALL SELECT N'wms.return_instruction_lines',   COUNT(*) FROM wms.return_instruction_lines
UNION ALL SELECT N'wms.return_instruction_serials', COUNT(*) FROM wms.return_instruction_serials
UNION ALL SELECT N'wms.return_serial_mismatches',   COUNT(*) FROM wms.return_serial_mismatches
UNION ALL SELECT N'wms.stop_shipments',             COUNT(*) FROM wms.stop_shipments
UNION ALL SELECT N'wms.fa_back_docs',               COUNT(*) FROM wms.fa_back_docs
UNION ALL SELECT N'wms.fa_back_rounds',             COUNT(*) FROM wms.fa_back_rounds
UNION ALL SELECT N'wms.fa_back_lines',              COUNT(*) FROM wms.fa_back_lines
UNION ALL SELECT N'wms.fa_back_moves',              COUNT(*) FROM wms.fa_back_moves
UNION ALL SELECT N'>> pallet disposition rework/refurbish', COUNT(*) FROM wms.pallets
          WHERE disposition IN (N'rework', N'refurbish')
UNION ALL SELECT N'>> pallet dang mang co stop',    COUNT(*) FROM wms.pallets WHERE stop_shipment = 1
UNION ALL SELECT N'>> stock_events RETURN_INSTRUCTION', COUNT(*) FROM wms.stock_events
          WHERE ref_type = N'RETURN_INSTRUCTION'
ORDER BY 1;

/* Danh sách pallet sắp xoá — chốt lại một lần, mọi bước sau dùng đúng danh sách
   này. Không lọc lại ở từng câu: lọc lại là có chỗ lọc lệch. */
DECLARE @doomed TABLE (pallet_db_id bigint PRIMARY KEY, pallet_id char(12));
INSERT INTO @doomed (pallet_db_id, pallet_id)
SELECT p.id, p.pallet_id
FROM   wms.pallets p
WHERE  p.disposition IN (N'rework', N'refurbish');

/* PRINT chỉ nhận BIỂU THỨC VÔ HƯỚNG, không nhận subquery (lỗi 1046). Phải
   gán ra biến trước. Chỗ DECLARE … = (SELECT …) thì hợp lệ, nên đừng nhìn mấy
   dòng DECLARE bên dưới rồi tưởng viết thẳng vào PRINT cũng được. */
DECLARE @soPalletXoa int = (SELECT COUNT(*) FROM @doomed);
PRINT N'';
PRINT N'    pallet se xoa: ' + CAST(@soPalletXoa AS nvarchar(10));

/* ========================================================================== */
/* 1. BẢNG CỦA ĐỢT 1 — trước, vì có FK sang fa_back_docs / stop_shipments     */
/* ========================================================================== */
PRINT N'';
PRINT N'--- 1. Bang cua dot 1 ---';
DECLARE @t sysname, @sql nvarchar(max);
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT v.t FROM (VALUES (N'fa_pallet_origin'), (N'fa_serial_conversions'),
                            (N'stop_shipment_pallet_releases'), (N'fa_serial_mismatches')) v(t);
OPEN cur; FETCH NEXT FROM cur INTO @t;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF EXISTS (SELECT 1 FROM sys.tables x JOIN sys.schemas s ON s.schema_id = x.schema_id
               WHERE s.name = N'wms' AND x.name = @t)
    BEGIN
        IF @WhatIf = 0
        BEGIN
            SET @sql = N'DELETE FROM wms.' + QUOTENAME(@t) + N';';
            EXEC sp_executesql @sql;
            PRINT N'    wms.' + @t + N': xoa ' + CAST(@@ROWCOUNT AS nvarchar(10));
        END
        ELSE PRINT N'    wms.' + @t + N': SE xoa toan bo';
    END
    ELSE PRINT N'    wms.' + @t + N': chua tao — bo qua';
    FETCH NEXT FROM cur INTO @t;
END
CLOSE cur; DEALLOCATE cur;

/* ========================================================================== */
/* 2. LUỒNG BACK + TÁI GIA CÔNG + STOP — con trước, cha sau                   */
/* ========================================================================== */
PRINT N'';
PRINT N'--- 2. Phieu va so sach ---';
IF @WhatIf = 0
BEGIN
    DELETE FROM wms.fa_back_lines;   PRINT N'    fa_back_lines             : ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.fa_back_moves;   PRINT N'    fa_back_moves             : ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.fa_back_rounds;  PRINT N'    fa_back_rounds            : ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.fa_back_docs;    PRINT N'    fa_back_docs              : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE FROM wms.return_serial_mismatches;
    PRINT N'    return_serial_mismatches  : ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.return_instruction_serials;   -- TRƯỚC phiếu, xem đầu file
    PRINT N'    return_instruction_serials: ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.return_instruction_lines;
    PRINT N'    return_instruction_lines  : ' + CAST(@@ROWCOUNT AS nvarchar(10));
    DELETE FROM wms.return_instructions;
    PRINT N'    return_instructions       : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    /* GỠ CỜ TRƯỚC KHI XOÁ PHIẾU STOP. Xoá phiếu mà để cờ lại là pallet bị khoá
       dưới một phiếu KHÔNG CÒN TỒN TẠI: màn Stop shipment không liệt kê nó nữa,
       mà cổng chặn xuất vẫn đọc cờ. Không màn nào gỡ được. */
    UPDATE wms.pallets SET stop_shipment = 0,
                           updated_at = SYSDATETIME(), updated_by = SUSER_SNAME()
    WHERE  stop_shipment = 1;
    PRINT N'    go co stop tren pallet    : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE FROM wms.stop_shipments;  PRINT N'    stop_shipments            : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE FROM wms.stock_events WHERE ref_type = N'RETURN_INSTRUCTION';
    PRINT N'    stock_events cua phieu    : ' + CAST(@@ROWCOUNT AS nvarchar(10));
END
ELSE PRINT N'    SE xoa toan bo fa_back_* + return_* + stop_shipments, va go co stop';

/* ========================================================================== */
/* 3. DỌN CHỖ TRỎ VÀO PALLET SẮP XOÁ                                         */
/* ========================================================================== */
PRINT N'';
PRINT N'--- 3. Don tham chieu toi pallet ---';
IF @WhatIf = 0
BEGIN
    /* 3a. Cột cho phép NULL -> bỏ mối nối, GIỮ dòng. Phiếu kiểm kê, phiếu NG,
           kế hoạch xếp hàng, ảnh chuyến xe vẫn còn nguyên. */
    UPDATE z SET z.lot_id = NULL FROM inv.inventory_count_lines z
        JOIN @doomed d ON d.pallet_db_id = z.lot_id;
    PRINT N'    inv.inventory_count_lines   SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.lot_id = NULL FROM inv.inventory_move_lines z
        JOIN @doomed d ON d.pallet_db_id = z.lot_id;
    PRINT N'    inv.inventory_move_lines    SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.lot_id = NULL FROM qc.ng_inspections z
        JOIN @doomed d ON d.pallet_db_id = z.lot_id;
    PRINT N'    qc.ng_inspections           SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.pallet_id = NULL FROM qc.ng_inspection_items z
        JOIN @doomed d ON d.pallet_db_id = z.pallet_id;
    PRINT N'    qc.ng_inspection_items      SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.wms_pallet_id = NULL FROM stw.stowage_pallets z
        JOIN @doomed d ON d.pallet_db_id = z.wms_pallet_id;
    PRINT N'    stw.stowage_pallets         SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.bottom_pallet_id = NULL FROM trip.pallet_lists z
        JOIN @doomed d ON d.pallet_db_id = z.bottom_pallet_id;
    PRINT N'    trip.pallet_lists bottom    SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.top_pallet_id = NULL FROM trip.pallet_lists z
        JOIN @doomed d ON d.pallet_db_id = z.top_pallet_id;
    PRINT N'    trip.pallet_lists top       SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    UPDATE z SET z.pallet_id = NULL FROM trip.shipment_trip_photos z
        JOIN @doomed d ON d.pallet_db_id = z.pallet_id;
    PRINT N'    trip.shipment_trip_photos   SET NULL: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    /* 3b. Cột NOT NULL -> phải XOÁ DÒNG. Con trước cha. */
    DELETE b FROM si.shipment_instruction_boxes b
        JOIN si.shipment_instruction_pallets sp ON sp.id = b.si_pallet_id
        JOIN @doomed d ON d.pallet_db_id = sp.pallet_id;
    PRINT N'    si.shipment_instruction_boxes  XOA : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE sp FROM si.shipment_instruction_pallets sp
        JOIN @doomed d ON d.pallet_db_id = sp.pallet_id;
    PRINT N'    si.shipment_instruction_pallets XOA: ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE z FROM trip.pallet_list_lines z
        JOIN @doomed d ON d.pallet_db_id = z.pallet_id;
    PRINT N'    trip.pallet_list_lines         XOA : ' + CAST(@@ROWCOUNT AS nvarchar(10));
END
ELSE PRINT N'    SE SET NULL 8 cot va XOA dong o 3 bang (xem dau file)';

/* ========================================================================== */
/* 4. XOÁ PALLET TÁI GIA CÔNG                                                */
/* ========================================================================== */
PRINT N'';
PRINT N'--- 4. Pallet tai gia cong ---';
IF @WhatIf = 0
BEGIN
    DELETE se FROM wms.stock_events se JOIN @doomed d ON d.pallet_db_id = se.pallet_id;
    PRINT N'    stock_events cua pallet   : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE bl FROM wms.box_lines bl
        JOIN wms.boxes b ON b.id = bl.box_id
        JOIN @doomed d   ON d.pallet_db_id = b.lot_id;
    PRINT N'    box_lines                 : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE b FROM wms.boxes b JOIN @doomed d ON d.pallet_db_id = b.lot_id;
    PRINT N'    boxes                     : ' + CAST(@@ROWCOUNT AS nvarchar(10));

    DELETE p FROM wms.pallets p JOIN @doomed d ON d.pallet_db_id = p.id;
    PRINT N'    pallets                   : ' + CAST(@@ROWCOUNT AS nvarchar(10));
END
ELSE
    SELECT (SELECT COUNT(*) FROM @doomed)                                AS [pallet],
           (SELECT COUNT(*) FROM wms.boxes b JOIN @doomed d ON d.pallet_db_id = b.lot_id) AS [thung],
           (SELECT COUNT(*) FROM wms.box_lines bl JOIN wms.boxes b ON b.id = bl.box_id
                             JOIN @doomed d ON d.pallet_db_id = b.lot_id)                 AS [dong_thung],
           (SELECT COUNT(*) FROM wms.stock_events se JOIN @doomed d ON d.pallet_db_id = se.pallet_id) AS [lich_su];

/* ========================================================================== */
/* 5. KIỂM LẠI                                                                */
/* ========================================================================== */
PRINT N'';
PRINT N'--- 5. Sau khi xoa ---';
SELECT N'wms.return_instructions' AS [bang], COUNT(*) AS [con_lai] FROM wms.return_instructions
UNION ALL SELECT N'wms.return_instruction_lines',   COUNT(*) FROM wms.return_instruction_lines
UNION ALL SELECT N'wms.return_instruction_serials', COUNT(*) FROM wms.return_instruction_serials
UNION ALL SELECT N'wms.return_serial_mismatches',   COUNT(*) FROM wms.return_serial_mismatches
UNION ALL SELECT N'wms.stop_shipments',             COUNT(*) FROM wms.stop_shipments
UNION ALL SELECT N'wms.fa_back_docs',               COUNT(*) FROM wms.fa_back_docs
UNION ALL SELECT N'wms.fa_back_rounds',             COUNT(*) FROM wms.fa_back_rounds
UNION ALL SELECT N'wms.fa_back_lines',              COUNT(*) FROM wms.fa_back_lines
UNION ALL SELECT N'wms.fa_back_moves',              COUNT(*) FROM wms.fa_back_moves
UNION ALL SELECT N'pallet disposition rework',      COUNT(*) FROM wms.pallets
          WHERE disposition IN (N'rework', N'refurbish')
UNION ALL SELECT N'pallet mang co stop',            COUNT(*) FROM wms.pallets WHERE stop_shipment = 1
ORDER BY 1;

PRINT N'';
DECLARE @mocoi int = (SELECT COUNT(*) FROM wms.pallets WHERE stop_shipment = 1);
DECLARE @sotPallet int = (SELECT COUNT(*) FROM wms.pallets
                          WHERE disposition IN (N'rework', N'refurbish'));
IF @mocoi > 0
    PRINT N'!!! con ' + CAST(@mocoi AS nvarchar(10)) + N' pallet mang co stop ma khong phieu nao giai thich';
ELSE IF @sotPallet > 0 AND @WhatIf = 0
    PRINT N'!!! con ' + CAST(@sotPallet AS nvarchar(10)) + N' pallet rework chua xoa duoc';
ELSE
    PRINT N'OK: sach.';

IF @WhatIf = 0
BEGIN
    COMMIT TRANSACTION;
    PRINT N'';
    PRINT N'=== DA XOA THAT (COMMIT) ===';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'=== WhatIf = 1: DA ROLLBACK, khong ghi gi. Dat @WhatIf = 0 de xoa that. ===';
END

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'!!! LOI — da ROLLBACK, DB khong doi gi !!!';
    THROW;
END CATCH
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== HET ===';
GO
