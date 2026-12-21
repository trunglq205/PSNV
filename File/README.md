/* ============================================================================
   CẤP PHÁT PALLET ID — mở bảng đặt chỗ cho CẢ hàng Normal      (đợt 3c, bổ sung)
   ----------------------------------------------------------------------------
   Chạy SAU fa_pallet_dat_cho_schema.sql.

   ┌─ VÌ SAO LẠI SỬA TIẾP ─────────────────────────────────────────────────┐
   │ Lượt trước tôi dựng wms.fa_pallet_origin cho Pallet ID trắng của FA và │
   │ nói "không cần bảng thứ hai". Đúng về nguyên tắc nhưng THIẾU MỘT NHÁNH:│
   │ màn Web "In Pallet ID" đã cấp mã cho hàng NORMAL từ trước, và nó nhớ   │
   │ "trang cuối đã in" bằng localStorage của trình duyệt — nên hai người in│
   │ cùng category + cùng ngày trên hai máy nhận DẢI SỐ CHỒNG NHAU.         │
   │                                                                       │
   │ Với kiểu in 24 tem/trang thì chuyện đó còn mờ. Chuyển sang "in số kế   │
   │ tiếp" là thành lỗi trực diện: hai người bấm ra đúng một số.            │
   │                                                                       │
   │ Nên máy chủ phải giữ sổ số đã cấp, cho CẢ BA loại. Mà bảng đang chặn:  │
   │ back_doc_id NOT NULL + FK sang fa_back_docs, trong khi pallet Normal   │
   │ không thuộc phiếu nào.                                                │
   └───────────────────────────────────────────────────────────────────────┘

   BA VIỆC
     1. Đổi tên  wms.fa_pallet_origin -> wms.pallet_id_issues
        Tên cũ nói "nguồn gốc pallet của FA"; nay bảng giữ cả mã hàng Normal
        nên tên đó sai. Đổi luôn tên ràng buộc / chỉ mục cho khỏi nửa vời.
     2. back_doc_id -> NULL được   (Normal: NULL · stop/rework: id phiếu back)
     3. CHECK kind thêm 'normal'   (đang chỉ có stop | rework)

   KHÔNG xoá dữ liệu, không đụng bảng nào khác.
   Chốt _DEV cứng · @WhatIf = 1 mặc định · một transaction · chạy lại được.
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

IF  NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
                WHERE s.name = N'wms' AND t.name = N'fa_pallet_origin')
AND NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
                WHERE s.name = N'wms' AND t.name = N'pallet_id_issues')
BEGIN
    RAISERROR(N'DUNG LAI: khong thay ca fa_pallet_origin lan pallet_id_issues. Chay hai script truoc da.',
              16, 1);
    SET NOEXEC ON;
END
GO

/* ⚠ CHỈ MỘT CHỖ ĐẶT @WhatIf. */
DECLARE @WhatIf bit = 1;   /* <<< ĐẶT 0 ĐỂ GHI THẬT */

PRINT N'=== DB: ' + DB_NAME() + N' | WhatIf = ' + CAST(@WhatIf AS nvarchar(1)) + N' ===';
PRINT N'';

BEGIN TRY
BEGIN TRANSACTION;

DECLARE @n int;

/* ---- 1. Đổi tên bảng -------------------------------------------------- */
IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
           WHERE s.name = N'wms' AND t.name = N'fa_pallet_origin')
BEGIN
    SET @n = (SELECT COUNT(*) FROM wms.fa_pallet_origin);
    PRINT N'1. DOI TEN wms.fa_pallet_origin -> wms.pallet_id_issues ('
          + CAST(@n AS nvarchar(10)) + N' dong)';
    IF @WhatIf = 0 EXEC sp_rename N'wms.fa_pallet_origin', N'pallet_id_issues', N'OBJECT';
END
ELSE PRINT N'1. Da ten pallet_id_issues — bo qua';

/* ---- 2. Đổi tên ràng buộc + chỉ mục ----------------------------------- */
/* Giữ tiền tố fapo_ sau khi bảng đã đổi tên là đúng kiểu nửa vời mà tôi vẫn
   chê. Đổi nốt. sp_rename cho index phải truyền 'schema.bang.ten_index'. */
IF @WhatIf = 0
BEGIN
    /* Khai HẾT biến ở ngoài vòng lặp. DECLARE trong thân WHILE tuy chạy được
       (biến thuộc phạm vi batch, mỗi vòng chỉ gán lại) nhưng đọc lên dễ tưởng
       khai trùng — và đây là script người khác sẽ phải đọc lại khi nó hỏng. */
    DECLARE @old sysname, @new sysname, @kind nvarchar(20);
    DECLARE @qualified nvarchar(400), @idxPath nvarchar(400);
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT v.o, v.n, v.k FROM (VALUES
            (N'pk_fa_pallet_origin', N'pk_pallet_id_issues',  N'OBJECT'),
            (N'fk_fapo_doc',         N'fk_pii_back_doc',      N'OBJECT'),
            (N'ck_fapo_kind',        N'ck_pii_kind',          N'OBJECT'),
            (N'df_fapo_del',         N'df_pii_del',           N'OBJECT'),
            (N'df_fapo_at',          N'df_pii_at',            N'OBJECT'),
            (N'ux_fapo_lot_no',      N'ux_pii_lot_no',        N'INDEX'),
            (N'ux_fapo_pallet',      N'ux_pii_pallet',        N'INDEX'),
            (N'ix_fapo_doc_round',   N'ix_pii_doc_round',     N'INDEX'),
            (N'ix_fapo_cho_hang',    N'ix_pii_cho_hang',      N'INDEX')
        ) v(o, n, k);
    OPEN cur; FETCH NEXT FROM cur INTO @old, @new, @kind;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @kind = N'INDEX'
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.indexes
                       WHERE object_id = OBJECT_ID(N'wms.pallet_id_issues') AND name = @old)
            BEGIN
                SET @idxPath = N'wms.pallet_id_issues.' + @old;
                EXEC sp_rename @idxPath, @new, N'INDEX';
                PRINT N'   index  ' + @old + N' -> ' + @new;
            END
        END
        ELSE IF EXISTS (SELECT 1 FROM sys.objects o
                        JOIN sys.schemas s ON s.schema_id = o.schema_id
                        WHERE s.name = N'wms' AND o.name = @old)
        BEGIN
            /* ⚠ sp_rename cho RÀNG BUỘC đòi hai thứ mà bản trước thiếu cả hai,
               nên nó ném 15225 "No item by the name of ...":
                 · tên phải CÓ SCHEMA  -> N'wms.' + @old
                 · phải truyền @itemtype = 'OBJECT'
               Và tham số đầu phải là BIẾN, không nhận biểu thức nối chuỗi, nên
               gán ra @qualified trước. */
            SET @qualified = N'wms.' + @old;
            EXEC sp_rename @qualified, @new, N'OBJECT';
            PRINT N'   object ' + @old + N' -> ' + @new;
        END
        FETCH NEXT FROM cur INTO @old, @new, @kind;
    END
    CLOSE cur; DEALLOCATE cur;
END
ELSE PRINT N'2. (WhatIf = 1 — chua doi ten rang buoc/chi muc)';

/* ---- 3. back_doc_id -> NULL được -------------------------------------- */
/* Cột nằm trong chỉ mục ix_pii_doc_round nên phải bỏ chỉ mục trước (lỗi 5074),
   rồi tạo lại — cùng bài học với ux_fapo_pallet lượt trước. */
IF @WhatIf = 0
BEGIN
    IF EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'wms.pallet_id_issues') AND name = N'ix_pii_doc_round')
    BEGIN
        DROP INDEX ix_pii_doc_round ON wms.pallet_id_issues;
        PRINT N'3a. bo tam ix_pii_doc_round';
    END

    EXEC sp_executesql N'ALTER TABLE wms.pallet_id_issues ALTER COLUMN back_doc_id bigint NULL;';
    PRINT N'3b. back_doc_id -> NULL duoc';

    /* Tạo lại, nay lọc thêm back_doc_id IS NOT NULL: mã hàng Normal mang NULL
       và không có lý do gì nằm trong chỉ mục tra theo phiếu. */
    EXEC sp_executesql N'
        CREATE INDEX ix_pii_doc_round ON wms.pallet_id_issues (back_doc_id, round)
            WHERE back_doc_id IS NOT NULL AND is_deleted = 0;';
    PRINT N'3c. tao lai ix_pii_doc_round (them loc back_doc_id IS NOT NULL)';
END
ELSE PRINT N'3. (WhatIf = 1 — chua noi back_doc_id)';

/* ---- 4. CHECK kind thêm 'normal' -------------------------------------- */
/* Tên CHECK do SQL Server tự sinh nếu lượt trước đặt khác, nên tra từ
   sys.check_constraints theo CỘT chứ không đoán tên. */
IF @WhatIf = 0
BEGIN
    DECLARE @ck sysname = (
        SELECT TOP 1 cc.name
        FROM   sys.check_constraints cc
        JOIN   sys.columns c ON c.object_id = cc.parent_object_id
                            AND c.column_id = cc.parent_column_id
        WHERE  cc.parent_object_id = OBJECT_ID(N'wms.pallet_id_issues')
          AND  c.name = N'kind');

    IF @ck IS NOT NULL
    BEGIN
        /* Tham số đầu của sp_executesql phải là BIẾN hoặc HẰNG, không nhận biểu
           thức nối chuỗi — gán ra biến trước. QUOTENAME để tên ràng buộc lạ
           cũng không vỡ câu. */
        DECLARE @sqlDropCk nvarchar(400) =
            N'ALTER TABLE wms.pallet_id_issues DROP CONSTRAINT ' + QUOTENAME(@ck) + N';';
        EXEC sp_executesql @sqlDropCk;
        PRINT N'4a. bo CHECK cu: ' + @ck;
    END

    EXEC sp_executesql N'
        ALTER TABLE wms.pallet_id_issues WITH CHECK
            ADD CONSTRAINT ck_pii_kind CHECK (kind IN (N''normal'', N''stop'', N''rework''));';
    PRINT N'4b. them CHECK ck_pii_kind (normal | stop | rework)';

    /* KHÔNG thêm ràng buộc "stop/rework bắt buộc có back_doc_id".
       Bản trước của script này có, và nó SAI:

         · Lúc in, tem còn TRẮNG — chưa có box/serial nào. FA nhiều khi chưa
           thể biết nó sẽ thuộc phiếu nào, nên ràng buộc đó chặn luôn việc in.
         · Riêng Stop shipment thì phiếu là của OQC; FA không có lý do gì biết
           ID phiếu.
         · Và không cần: phiếu được suy từ NỘI DUNG pallet lúc nhận hàng —
           TNTX tra wms.return_instruction_serials, stop khớp luật phạm vi
           (xem FaBackRepository.FindDeliverableByPalletAsync). Không câu nghiệp
           vụ nào đọc cột back_doc_id này cả.

       Cột vẫn giữ (nullable) để khai TUỲ CHỌN khi FA thật sự biết phiếu.
       Dọn ràng buộc cũ nếu lượt chạy trước đã tạo nó. */
    IF EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'wms.pallet_id_issues')
                 AND name = N'ck_pii_doc_theo_kind')
    BEGIN
        EXEC sp_executesql N'ALTER TABLE wms.pallet_id_issues DROP CONSTRAINT ck_pii_doc_theo_kind;';
        PRINT N'4c. da BO CHECK ck_pii_doc_theo_kind (khong can, va chan viec in tem)';
    END
    ELSE PRINT N'4c. khong co ck_pii_doc_theo_kind — dung nhu mong doi';
END
ELSE PRINT N'4. (WhatIf = 1 — chua sua CHECK)';

/* ---- 5. Kiểm lại ------------------------------------------------------ */
PRINT N'';
PRINT N'--- 5. Sau khi sua ---';
IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
           WHERE s.name = N'wms' AND t.name = N'pallet_id_issues')
BEGIN
    SELECT  c.name AS [cot], TYPE_NAME(c.user_type_id) AS [kieu],
            CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END AS [null_duoc]
    FROM    sys.columns c
    WHERE   c.object_id = OBJECT_ID(N'wms.pallet_id_issues')
    ORDER BY c.column_id;

    SELECT  i.name AS [chi_muc],
            CASE WHEN i.is_unique = 1 THEN N'UNIQUE' ELSE N'' END AS [unique_khong],
            ISNULL(i.filter_definition, N'(khong loc)') AS [dieu_kien_loc]
    FROM    sys.indexes i
    WHERE   i.object_id = OBJECT_ID(N'wms.pallet_id_issues') AND i.type > 0
    ORDER BY i.name;

    SELECT  cc.name AS [check_rang_buoc], cc.definition AS [dieu_kien]
    FROM    sys.check_constraints cc
    WHERE   cc.parent_object_id = OBJECT_ID(N'wms.pallet_id_issues')
    ORDER BY cc.name;
END

IF @WhatIf = 0
BEGIN
    COMMIT TRANSACTION;
    PRINT N'';
    PRINT N'=== DA GHI THAT (COMMIT) ===';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'=== WhatIf = 1: DA ROLLBACK. Dat @WhatIf = 0 de ghi that. ===';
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
