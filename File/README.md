/* ============================================================================
   DỮ LIỆU GIẢ: 1 SI "đã hoàn thành 100%" để thử kiểm kê shipment
   ----------------------------------------------------------------------------
   Vì sao: DEV hiện không có SI nào đạt điều kiện, nên màn "Tạo phiếu" ở tab
   KK-S không có gì để chọn.

   Script này GHI DỮ LIỆU. Nó tạo:
     • 1 wms.shipment_instructions          si_no = 'DUMMY-KK-001'
     • n wms.shipment_instruction_lines     mỗi (pallet, model) một dòng
     • n wms.shipment_instruction_pallets   trạng thái 'picked'
     • m wms.shipment_instruction_boxes     cho nhánh lấy THEO THÙNG

   Nó KHÔNG đụng pallet, thùng, vị trí hay tồn kho — chỉ thêm các dòng kế
   hoạch TRỎ TỚI pallet có sẵn. Hàng trong kho không bị dời, không bị trừ.

   CHẠY LẠI ĐƯỢC: mở đầu script tự xoá nguyên bộ dummy của lần trước (và cả
   phiếu kiểm kê đã sinh từ nó, nếu có), rồi dựng lại.

   XOÁ HẲN:  đặt @OnlyCleanup = 1 rồi chạy. Xem mục 1.

   CHỌN PALLET THẾ NÀO (mục 3):
     • chỉ pallet CÒN VỊ TRÍ trong kho — không có vị trí thì phiếu kiểm kê
       không sinh được dòng;
     • chỉ pallet CHƯA BỊ SI NÀO GIỮ (pending/picked) — để không phá luồng
       phân bổ của SI thật đang chạy;
     • ưu tiên một pallet có TỪ 2 MODEL TRỞ LÊN cho nhánh theo thùng: đó là ca
       đáng thử nhất, vì nó cho ra HAI dòng phiếu trên CÙNG một pallet, chỉ
       khác nhau ở cột model — đúng thứ cột model mới sinh ra để giải quyết.

   Các tổ hợp cột chép đúng từ code thật (ShipmentInstructionRepository):
     pick_mode='pallet' + unit_type='pallet' + is_fifo=1
     pick_mode='fifo'   + unit_type='box'    + is_fifo=1
   Có CHECK constraint CK_si_pallets_mode_fifo ràng hai cột này với nhau, nên
   KHÔNG tự chế tổ hợp khác.

   Chạy trên DEV. Sai database thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay GHI DU LIEU, chi chay tren database _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO

/* ========================================================================
   MỘT BATCH DUY NHẤT: biến không sống qua GO.
   ======================================================================== */
DECLARE @SiNo         nvarchar(50) = N'DUMMY-KK-001';
DECLARE @OnlyCleanup  bit          = 0;   -- 1 = chỉ xoá dummy rồi dừng
DECLARE @Actor        nvarchar(50) = N'dummy-script';

DECLARE @siId bigint, @palletMulti bigint, @n int;

-- Bảng tạm sống theo PHIÊN, không theo batch: chạy script lần thứ hai trong
-- cùng một cửa sổ SSMS mà không dọn là "There is already an object named
-- '#cand'", và script chết trước khi làm gì.
DROP TABLE IF EXISTS #cand;
DROP TABLE IF EXISTS #pick;
DROP TABLE IF EXISTS #line;

BEGIN TRY
    BEGIN TRAN;

    /* ===== 1. DỌN BỘ DUMMY CŨ ========================================= */
    PRINT N'';
    PRINT N'--- 1. Don bo dummy cu (neu co) ---';

    SELECT @siId = id FROM wms.shipment_instructions WHERE si_no = @SiNo;

    IF @siId IS NOT NULL
    BEGIN
        -- Phiếu kiểm kê đã sinh từ SI này: xoá luôn, nếu không thì SI sẽ
        -- không hiện lại trong danh sách "chưa có phiếu".
        DELETE icl
        FROM   wms.inventory_count_lines icl
        JOIN   wms.inventory_counts c ON c.id = icl.count_id
        WHERE  c.source_ref = @SiNo AND c.count_type = N'shipment';
        PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong phieu kiem ke';

        DELETE FROM wms.inventory_counts
        WHERE  source_ref = @SiNo AND count_type = N'shipment';
        PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' phieu kiem ke';

        DELETE sb
        FROM   wms.shipment_instruction_boxes sb
        JOIN   wms.shipment_instruction_lines l ON l.id = sb.line_id
        WHERE  l.si_id = @siId;
        PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong _boxes';

        DELETE sp
        FROM   wms.shipment_instruction_pallets sp
        JOIN   wms.shipment_instruction_lines l ON l.id = sp.line_id
        WHERE  l.si_id = @siId;
        PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong _pallets';

        DELETE FROM wms.shipment_instruction_lines WHERE si_id = @siId;
        PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong _lines';

        DELETE FROM wms.shipment_instructions WHERE id = @siId;
        PRINT N'   xoa SI ' + @SiNo;
        SET @siId = NULL;
    END
    ELSE
        PRINT N'   khong co gi de xoa';

    IF @OnlyCleanup = 1
    BEGIN
        COMMIT;
        PRINT N'';
        PRINT N'=== @OnlyCleanup = 1 -> da xoa xong, khong tao moi. ===';
        RETURN;
    END

    /* ===== 2. PALLET ĐỦ ĐIỀU KIỆN ===================================== */
    PRINT N'';
    PRINT N'--- 2. Tim pallet du dieu kien ---';

    -- (pallet, model) kèm SL và số thùng, chỉ pallet CÒN VỊ TRÍ và CHƯA BỊ GIỮ.
    SELECT  b.lot_id              AS pallet_key,
            bl.model              AS model,
            SUM(bl.qty)           AS qty,
            COUNT(DISTINCT b.id)  AS boxes
    INTO    #cand
    FROM        wms.box_lines bl
    JOIN        wms.boxes     b ON b.id = bl.box_id AND b.is_deleted = 0
    JOIN        wms.pallets   p ON p.id = b.lot_id  AND p.is_deleted = 0
    JOIN        master.locators loc ON loc.id = p.locator_id
    WHERE   bl.is_deleted = 0
      AND   bl.model IS NOT NULL
      AND   p.stop_shipment = 0
      AND   NOT EXISTS (SELECT 1 FROM wms.shipment_instruction_pallets sp
                        WHERE sp.pallet_id = p.id
                          AND sp.shipment_status IN (N'pending', N'picked'))
      -- thùng đã bị SI khác giữ thì không đụng tới
      AND   NOT EXISTS (SELECT 1 FROM wms.shipment_instruction_boxes sb
                        WHERE sb.box_id = b.id)
    GROUP   BY b.lot_id, bl.model
    HAVING  SUM(bl.qty) > 0;

    SELECT @n = COUNT(*) FROM #cand;
    PRINT N'   ' + CAST(@n AS nvarchar(10)) + N' cap (pallet, model) du dieu kien';

    IF @n = 0
    BEGIN
        ROLLBACK;
        PRINT N'';
        PRINT N'DUNG: khong co pallet nao du dieu kien.';
        PRINT N'  Can pallet: chua xoa, CON VI TRI, stop_shipment = 0,';
        PRINT N'  chua bi SI nao giu, va co dong wms.box_lines voi model.';
        PRINT N'  -> Kiem tra lai du lieu kho trong DEV truoc.';
        RETURN;
    END

    -- Pallet nhiều model nhất (>= 2) cho nhánh THEO THÙNG.
    SELECT TOP 1 @palletMulti = pallet_key
    FROM    #cand
    GROUP   BY pallet_key
    HAVING  COUNT(*) >= 2
    ORDER   BY COUNT(*) DESC, pallet_key;

    IF @palletMulti IS NULL
        PRINT N'   (khong co pallet nao >= 2 model -> bo qua ca "mot pallet hai dong")';
    ELSE
        PRINT N'   pallet nhieu model: id = ' + CAST(@palletMulti AS nvarchar(20));

    -- Dòng sẽ tạo:
    --   mode 'fifo'  : mọi model của pallet nhiều model  -> nhánh theo thùng
    --   mode 'pallet': tối đa 2 pallet CHỈ CÓ 1 model    -> nhánh nguyên pallet
    -- KHONG co cot line_no o day: so thu tu dong duoc danh o #line ben duoi.
    -- Mot cot line_no "tam" luon bang 0 nam canh cot that la moi goi nham.
    SELECT  pallet_key, model, qty, boxes,
            CAST(N'fifo' AS nvarchar(20)) AS mode
    INTO    #pick
    FROM    #cand
    WHERE   pallet_key = @palletMulti;

    INSERT INTO #pick (pallet_key, model, qty, boxes, mode)
    SELECT TOP 2 c.pallet_key, c.model, c.qty, c.boxes, N'pallet'
    FROM    #cand c
    WHERE   c.pallet_key <> ISNULL(@palletMulti, -1)
      AND   1 = (SELECT COUNT(*) FROM #cand z WHERE z.pallet_key = c.pallet_key)
    ORDER   BY c.qty DESC, c.pallet_key;

    -- Chưa có dòng nào (vd mọi pallet đều nhiều model) -> lấy đại 2 cặp
    IF NOT EXISTS (SELECT 1 FROM #pick)
        INSERT INTO #pick (pallet_key, model, qty, boxes, mode)
        SELECT TOP 2 pallet_key, model, qty, boxes, N'fifo'
        FROM   #cand ORDER BY qty DESC, pallet_key;

    -- Đánh số dòng bằng cách DỰNG LẠI bảng, không UPDATE qua CTE.
    --
    -- Bản trước là `WITH num AS (SELECT line_no, rn = ROW_NUMBER() ...)
    -- UPDATE num SET line_no = rn`. Lối đó có thể chạy, nhưng "gán một cột cơ
    -- sở từ một cột do hàm cửa sổ sinh ra, xuyên qua CTE" là chỗ tôi không
    -- chắc và cũng không chạy thử được ở đây. Dựng bảng mới thì không có gì
    -- phải đoán.
    --
    -- (mode, pallet_key, model) là khoá TOÀN PHẦN: #cand gom theo
    -- (pallet_key, model) nên không có hai dòng nào trùng -> số thứ tự xác
    -- định, chạy bao nhiêu lần cũng ra một kết quả.
    SELECT  pallet_key, model, qty, boxes, mode,
            line_no = ROW_NUMBER() OVER (ORDER BY mode, pallet_key, model)
    INTO    #line
    FROM    #pick;

    PRINT N'';
    PRINT N'   Se tao cac dong sau:';
    SELECT  p.line_no                       AS [Dong],
            p.mode                          AS [CachLay],
            RTRIM(pl.pallet_id)             AS [PalletID],
            loc.locator_code                AS [ViTri],
            p.model                         AS [Model],
            p.qty                           AS [SL],
            p.boxes                         AS [SoThung]
    FROM        #line p
    JOIN        wms.pallets    pl  ON pl.id  = p.pallet_key
    JOIN        master.locators loc ON loc.id = pl.locator_id
    ORDER   BY p.line_no;

    /* ===== 3. TẠO SI ================================================== */
    PRINT N'';
    PRINT N'--- 3. Tao SI ---';

    -- category / ship_mode: LẤY TỪ MỘT SI CÓ SẴN chứ không tự chế.
    -- Hai cột đó rất có thể có CHECK constraint hoặc là FK sang danh mục;
    -- gõ đại N'Export' / N'SEA' là đánh cược vào thứ không kiểm được từ đây.
    -- Giá trị đang chạy được trong DB thì chắc chắn hợp lệ.
    DECLARE @category nvarchar(50), @shipMode nvarchar(50), @packingType nvarchar(50);

    SELECT  TOP 1 @category = category, @shipMode = ship_mode, @packingType = packing_type
    FROM    wms.shipment_instructions
    WHERE   is_deleted = 0
    ORDER   BY id DESC;

    PRINT N'   muon category = ' + ISNULL(@category, N'(null)')
        + N', ship_mode = ' + ISNULL(@shipMode, N'(null)');

    -- Danh sách cột chép đúng câu INSERT của ShipmentInstructionRepository,
    -- nên mọi cột NOT NULL đều có mặt.
    INSERT INTO wms.shipment_instructions
        (doc_no, si_no, revision, category, ship_mode, etd_date, eta_date, vanning_date, cut_off_at,
         port_of_loading, port_of_discharge, country_code, forwarder_code, carrier_code, consignee_code,
         packing_type, is_white_film, is_case_mark, is_serial_required, pic_name, to_area_id,
         doc_status, description, header_note, is_deleted, created_at, created_by)
    VALUES
        (@SiNo, @SiNo, N'First', @category, @shipMode,
         DATEADD(DAY, 5, CAST(GETDATE() AS date)),      -- ETD
         DATEADD(DAY, 20, CAST(GETDATE() AS date)),     -- ETA
         DATEADD(DAY, 3, CAST(GETDATE() AS date)),      -- VANNING (hien tren phieu)
         NULL,
         NULL, NULL, NULL, NULL, NULL, NULL,
         @packingType, 0, 0, 0, @Actor, NULL,
         N'completed', N'DU LIEU GIA - thu kiem ke shipment', NULL, 0, SYSDATETIME(), NULL);

    SET @siId = CAST(SCOPE_IDENTITY() AS bigint);
    PRINT N'   SI id = ' + CAST(@siId AS nvarchar(20)) + N', si_no = ' + @SiNo;
    PRINT N'   vanning_date = ' + CONVERT(nvarchar(10), DATEADD(DAY, 3, CAST(GETDATE() AS date)), 103);

    /* ===== 4. DÒNG SI + DÒNG KẾ HOẠCH ================================= */
    PRINT N'';
    PRINT N'--- 4. Tao dong SI + dong ke hoach ---';

    -- qty_required = đúng SL sẽ lấy, qty_cut = 0 -> điều kiện
    -- qty_picked >= qty_required - qty_cut thoả.
    DECLARE @lines TABLE (line_id bigint, line_no int, pallet_key bigint,
                          model nvarchar(50), qty int, boxes int, mode nvarchar(20));

    INSERT INTO wms.shipment_instruction_lines
        (si_id, line_no, model, customer_material, po_no, packing_list_no, packing_item_no,
         invoice_no, so_no, so_item_no, qty_required, uom, package_plt, package_ctn)
    OUTPUT INSERTED.id, INSERTED.line_no
    INTO   @lines (line_id, line_no)
    SELECT  @siId, p.line_no, p.model, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, p.qty, N'PCS', NULL, p.boxes
    FROM    #line p;

    -- OUTPUT không mang được pallet_key/mode nên phải nối lại. Nối theo
    -- LINE_NO, không theo model: #line gom theo (pallet, model) nên hai pallet
    -- KHÁC NHAU hoàn toàn có thể cùng một model, và nối theo model+qty thì khi
    -- trùng cả hai sẽ gán bừa pallet này cho dòng kia — sai mà không báo gì.
    -- line_no lấy từ #line, duy nhất trong SI.
    UPDATE  t
    SET     t.pallet_key = p.pallet_key, t.model = p.model,
            t.qty = p.qty, t.boxes = p.boxes, t.mode = p.mode
    FROM    @lines t
    JOIN    #line  p ON p.line_no = t.line_no;

    IF EXISTS (SELECT 1 FROM @lines WHERE pallet_key IS NULL)
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: khong noi duoc dong SI voi pallet theo line_no.';
        RETURN;
    END

    DECLARE @tasks TABLE (task_id bigint, line_id bigint, pallet_key bigint,
                          model nvarchar(50), mode nvarchar(20));

    INSERT INTO wms.shipment_instruction_pallets
        (line_id, pallet_id, unit_type, box_planned, qty_planned, to_locator_id, assigned_to,
         pick_mode, is_fifo, approved_by, approved_at, shipment_status,
         picked_at, picked_by, created_at, created_by)
    OUTPUT INSERTED.id, INSERTED.line_id, INSERTED.pallet_id
    INTO   @tasks (task_id, line_id, pallet_key)
    SELECT  t.line_id,
            t.pallet_key,
            CASE WHEN t.mode = N'pallet' THEN N'pallet' ELSE N'box' END,
            t.boxes,
            t.qty,
            NULL, NULL,
            t.mode,          -- 'pallet' hoac 'fifo'
            1,               -- CK_si_pallets_mode_fifo: ca hai mode nay deu is_fifo = 1
            NULL, NULL,
            N'picked',
            SYSDATETIME(), @Actor, SYSDATETIME(), @Actor
    FROM    @lines t;

    UPDATE  k SET k.model = t.model, k.mode = t.mode
    FROM    @tasks k JOIN @lines t ON t.line_id = k.line_id;

    -- PRINT chỉ nhận biểu thức SCALAR. Nhét (SELECT COUNT(*) ...) thẳng vào là
    -- "Msg 1046 Subqueries are not allowed in this context", và đó là lỗi BIND
    -- nên nó giết CẢ BATCH — không phải chỉ dòng PRINT này. Gán ra biến trước.
    SELECT @n = COUNT(*) FROM @tasks;
    PRINT N'   ' + CAST(@n AS nvarchar(10)) + N' dong ke hoach, tat ca trang thai picked';

    /* ===== 5. THÙNG ĐÃ QUÉT (chỉ nhánh fifo) ========================== */
    PRINT N'';
    PRINT N'--- 5. Tao thung da quet cho nhanh theo thung ---';

    -- Nhánh fifo tính "đã lấy" từ wms.box_lines của thùng ĐÃ QUÉT, lọc đúng
    -- model của dòng. Không có dòng _boxes nào thì qty_picked = 0 và SI không
    -- bao giờ đạt 100%.
    INSERT INTO wms.shipment_instruction_boxes
        (line_id, si_pallet_id, box_no, box_id, assign_source, match_status,
         matched_at, picked_at, picked_by)
    SELECT  k.line_id, k.task_id, b.box_no, b.id, N'fifo', N'matched',
            SYSDATETIME(), SYSDATETIME(), @Actor
    FROM        @tasks k
    JOIN        wms.boxes     b  ON b.lot_id = k.pallet_key AND b.is_deleted = 0
    WHERE   k.mode = N'fifo'
      AND   EXISTS (SELECT 1 FROM wms.box_lines bl
                    WHERE bl.box_id = b.id AND bl.is_deleted = 0 AND bl.model = k.model)
      AND   NOT EXISTS (SELECT 1 FROM wms.shipment_instruction_boxes sb
                        WHERE sb.box_id = b.id);

    PRINT N'   ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' thung danh dau da quet';

    COMMIT;
    PRINT N'';
    PRINT N'=== Tao xong. ===';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT N'';
    PRINT N'LOI - da rollback, khong ghi gi:';
    PRINT N'  ' + ERROR_MESSAGE();
    PRINT N'  (dong ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
END CATCH
GO

/* ========================================================================
   6. KIEM CHUNG — dung DUNG cong thuc cua LineAggSql
   ------------------------------------------------------------------------
   Day la cau ma API dung de loc "SI hoan thanh 100%". Ra 1 dong voi
   DuDieuKien = 'CO' nghia la tab KK-S se thay SI nay.
   ======================================================================== */
PRINT N'';
PRINT N'--- 6. Kiem chung bang dung cong thuc cua API ---';
GO

WITH agg AS (
    SELECT  l.si_id,
            SUM(l.qty_required)                AS qty_required,
            SUM(ISNULL(l.qty_cut, 0))          AS qty_cut,
            SUM(ISNULL(t.qty_pending, 0))      AS qty_pending,
            SUM(ISNULL(t.qty_picked, 0))       AS qty_picked
    FROM        wms.shipment_instruction_lines l
    OUTER APPLY (
        SELECT
            SUM(CASE WHEN sp.shipment_status = N'pending'
                     THEN CASE WHEN sp.qty_planned > ISNULL(sc.qty, 0)
                               THEN sp.qty_planned - ISNULL(sc.qty, 0)
                               ELSE 0 END
                END) AS qty_pending,
            SUM(CASE WHEN sp.pick_mode = N'pallet' AND sp.shipment_status = N'picked'
                          THEN sp.qty_planned
                     WHEN sp.pick_mode <> N'pallet' AND sp.shipment_status IN (N'pending', N'picked')
                          THEN ISNULL(sc.qty, 0)
                END) AS qty_picked
        FROM wms.shipment_instruction_pallets sp
        OUTER APPLY (
            SELECT SUM(bl.qty) AS qty
            FROM wms.shipment_instruction_boxes sb
            JOIN wms.box_lines bl ON bl.box_id = sb.box_id AND bl.is_deleted = 0
                                 AND bl.model = l.model
            WHERE sb.si_pallet_id = sp.id AND sb.picked_at IS NOT NULL
        ) sc
        WHERE sp.line_id = l.id
    ) t
    GROUP   BY l.si_id
)
SELECT  s.si_no        AS [SoSI],
        s.doc_status   AS [TrangThai],
        s.vanning_date AS [NgayVanning],
        a.qty_required AS [SLYeuCau],
        a.qty_cut      AS [SLCat],
        a.qty_picked   AS [SLDaLay],
        a.qty_pending  AS [SLChoQuet],
        CASE WHEN s.doc_status = N'completed'
              AND a.qty_pending = 0
              AND a.qty_picked >= a.qty_required - a.qty_cut
             THEN N'CO' ELSE N'KHONG' END AS [DuDieuKien]
FROM        wms.shipment_instructions s
JOIN        agg a ON a.si_id = s.id
WHERE   s.si_no = N'DUMMY-KK-001';
GO

PRINT N'';
PRINT N'-> DuDieuKien = CO  : vao tab KK-S, bam "Tao phieu theo SI", se thay DUMMY-KK-001.';
PRINT N'-> DuDieuKien = KHONG: gui lai ket qua muc 2 va muc 6, dung tu sua tay.';
PRINT N'';
PRINT N'XOA HAN: mo lai script, dat @OnlyCleanup = 1 (dong ~60) roi chay.';
GO

SET NOEXEC OFF;
GO
