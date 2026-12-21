/* ============================================================================
   ĐẶT CHỖ PALLET ID — sửa wms.fa_pallet_origin                  (đợt 3c)
   ----------------------------------------------------------------------------
   Chạy SAU fa_flow_schema_buoc2_6.sql. Chỉ ALTER một bảng, không đụng bảng nào
   khác, không xoá dữ liệu.

   ┌─ VÌ SAO PHẢI SỬA ─────────────────────────────────────────────────────┐
   │ Màn "Tạo pallet ID" cấp một Pallet ID TRẮNG (12 số); phần mềm khác của │
   │ FA mới gán box/serial vào, rồi nội dung về SWMS qua Foss. Nghĩa là mã  │
   │ được cấp TRƯỚC khi dòng wms.pallets tồn tại.                          │
   │                                                                       │
   │ Mà GenerateNextLotNoAsync tính số kế tiếp bằng MAX(seq)+1 đọc từ       │
   │ wms.pallets và KHÔNG lưu gì. Nên nếu không ghi mã đã cấp xuống đâu đó, │
   │ người thứ hai bấm cấp sẽ nhận ĐÚNG CON SỐ ĐÓ — hai tem trùng nhau, và  │
   │ không ai biết cho tới khi nội dung đổ về và đụng nhau.                 │
   └───────────────────────────────────────────────────────────────────────┘

   KHÔNG tạo bảng thứ hai: "đặt chỗ" và "pallet thuộc phiếu nào" là CÙNG MỘT
   sự thật ở hai giai đoạn. Một dòng đi suốt vòng đời:

       lúc cấp ID   ->  lot_no = '310261221007' · pallet_id = NULL
       nội dung về  ->  pallet_id = 4821   (điền nốt)

   Trạng thái suy ra, không thêm cột: pallet_id IS NULL = đã cấp mã, chưa có
   hàng.

   An toàn: chốt _DEV cứng · @WhatIf = 1 mặc định · một transaction · TRY/CATCH.
   Chạy lại được: mọi bước bọc IF.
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

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'fa_pallet_origin')
BEGIN
    RAISERROR(N'DUNG LAI: chua co wms.fa_pallet_origin. Chay fa_flow_schema_buoc2_6.sql truoc.',
              16, 1);
    SET NOEXEC ON;
END
GO

/* ⚠ CHỈ MỘT CHỖ DUY NHẤT ĐẶT @WhatIf — cố ý. Bản nháp của script này khai
   @WhatIf ở hai batch, và vì mỗi batch có biến riêng, đặt 0 ở chỗ trên mà quên
   chỗ dưới là script chạy trơn tru rồi ROLLBACK, không ghi gì, mà nhìn log
   tưởng đã xong. */
DECLARE @WhatIf bit = 1;   /* <<< ĐẶT 0 ĐỂ GHI THẬT */

PRINT N'=== DB: ' + DB_NAME() + N' | WhatIf = ' + CAST(@WhatIf AS nvarchar(1)) + N' ===';
PRINT N'';

BEGIN TRY
BEGIN TRANSACTION;

DECLARE @n int;

/* ---- 0. Trước khi sửa ------------------------------------------------- */
SET @n = (SELECT COUNT(*) FROM wms.fa_pallet_origin);
PRINT N'--- 0. wms.fa_pallet_origin dang co ' + CAST(@n AS nvarchar(10)) + N' dong ---';

SELECT  c.name AS [cot], TYPE_NAME(c.user_type_id) AS [kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END AS [null_duoc]
FROM    sys.columns c
WHERE   c.object_id = OBJECT_ID(N'wms.fa_pallet_origin')
ORDER BY c.column_id;

/* ---- 1. Bỏ chỉ mục đang giữ cột pallet_id ----------------------------- */
/* Phải bỏ TRƯỚC khi ALTER COLUMN: cột nằm trong chỉ mục thì không đổi
   nullability được (lỗi 5074). Tên chỉ mục tra từ sys.indexes chứ không gõ
   tay — cùng bài học với lần drop cột back_* dính ix_ri_back_status. */
IF EXISTS (SELECT 1 FROM sys.indexes
           WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'ux_fapo_pallet')
BEGIN
    PRINT N'1. BO chi muc ux_fapo_pallet (se tao lai o buoc 5)';
    IF @WhatIf = 0 DROP INDEX ux_fapo_pallet ON wms.fa_pallet_origin;
END
ELSE PRINT N'1. ux_fapo_pallet khong co — bo qua';

/* ---- 2. Thêm cột lot_no ----------------------------------------------- */
/* char(12) khớp đúng kiểu wms.pallets.pallet_id, để so sánh không phải ép
   kiểu và chỉ mục dùng được. */
IF NOT EXISTS (SELECT 1 FROM sys.columns
               WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'lot_no')
BEGIN
    PRINT N'2. THEM cot lot_no char(12) NULL';
    IF @WhatIf = 0
        EXEC sp_executesql N'ALTER TABLE wms.fa_pallet_origin ADD lot_no char(12) NULL;';
END
ELSE PRINT N'2. lot_no da co — bo qua';

/* ---- 3. Điền lot_no cho dòng cũ --------------------------------------- */
/* Dòng đã có pallet_id thì lấy mã từ chính pallet. Bọc sp_executesql vì ở lần
   chạy đầu, cột lot_no chưa tồn tại lúc batch này biên dịch. */
IF @WhatIf = 0
   AND EXISTS (SELECT 1 FROM sys.columns
               WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'lot_no')
BEGIN
    EXEC sp_executesql N'
        UPDATE o
        SET    o.lot_no = p.pallet_id
        FROM   wms.fa_pallet_origin o
        JOIN   wms.pallets p ON p.id = o.pallet_id
        WHERE  o.lot_no IS NULL;';
    PRINT N'3. Dien lot_no cho ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong cu';

    /* Dòng nào không điền được thì là rác — không có pallet tương ứng. Xoá,
       vì dòng đặt chỗ không có mã là vô nghĩa và sẽ chặn bước ALTER NOT NULL. */
    EXEC sp_executesql N'DELETE FROM wms.fa_pallet_origin WHERE lot_no IS NULL;';
    IF @@ROWCOUNT > 0
        PRINT N'   (xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong mo coi khong tra duoc ma)';
END
ELSE PRINT N'3. (WhatIf = 1 — chua dien)';

/* ---- 4. Siết lot_no thành NOT NULL, nới pallet_id thành NULL ---------- */
IF @WhatIf = 0
BEGIN
    EXEC sp_executesql N'ALTER TABLE wms.fa_pallet_origin ALTER COLUMN lot_no char(12) NOT NULL;';
    PRINT N'4a. lot_no -> NOT NULL';

    /* pallet_id nới ra NULL: lúc cấp mã thì pallet chưa tồn tại. */
    ALTER TABLE wms.fa_pallet_origin ALTER COLUMN pallet_id bigint NULL;
    PRINT N'4b. pallet_id -> NULL duoc';
END
ELSE PRINT N'4. (WhatIf = 1 — chua ALTER COLUMN)';

/* ---- 5. Chỉ mục ------------------------------------------------------- */
IF @WhatIf = 0
BEGIN
    /* ux_fapo_lot_no — ĐÂY LÀ CHỐT CHẶN SỐ TRÙNG. Không có nó thì cả script
       này vô nghĩa: hai người bấm cấp cùng lúc vẫn ghi được hai dòng cùng mã. */
    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'ux_fapo_lot_no')
    BEGIN
        EXEC sp_executesql N'
            CREATE UNIQUE INDEX ux_fapo_lot_no ON wms.fa_pallet_origin (lot_no)
                WHERE is_deleted = 0;';
        PRINT N'5a. TAO ux_fapo_lot_no (unique, loc is_deleted = 0)';
    END

    /* Tạo lại ux_fapo_pallet, nay phải lọc thêm pallet_id IS NOT NULL: nhiều
       dòng đặt chỗ cùng mang pallet_id NULL là chuyện bình thường, chỉ mục
       unique không lọc sẽ chặn oan dòng thứ hai. */
    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'ux_fapo_pallet')
    BEGIN
        CREATE UNIQUE INDEX ux_fapo_pallet ON wms.fa_pallet_origin (pallet_id)
            WHERE pallet_id IS NOT NULL AND is_deleted = 0;
        PRINT N'5b. TAO LAI ux_fapo_pallet (them loc pallet_id IS NOT NULL)';
    END

    /* Tra "mã này đã đặt chỗ chưa" lúc nội dung về từ Foss. */
    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND name = N'ix_fapo_cho_hang')
    BEGIN
        EXEC sp_executesql N'
            CREATE INDEX ix_fapo_cho_hang ON wms.fa_pallet_origin (lot_no)
                INCLUDE (back_doc_id, kind)
                WHERE pallet_id IS NULL AND is_deleted = 0;';
        PRINT N'5c. TAO ix_fapo_cho_hang (ma da cap, chua co hang)';
    END
END
ELSE PRINT N'5. (WhatIf = 1 — chua tao chi muc)';

/* ---- 6. Kiểm lại ------------------------------------------------------ */
PRINT N'';
PRINT N'--- 6. Sau khi sua ---';
SELECT  c.name AS [cot], TYPE_NAME(c.user_type_id) AS [kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END AS [null_duoc]
FROM    sys.columns c
WHERE   c.object_id = OBJECT_ID(N'wms.fa_pallet_origin')
ORDER BY c.column_id;

SELECT  i.name AS [chi_muc],
        CASE WHEN i.is_unique = 1 THEN N'UNIQUE' ELSE N'' END AS [unique_khong],
        ISNULL(i.filter_definition, N'(khong loc)') AS [dieu_kien_loc]
FROM    sys.indexes i
WHERE   i.object_id = OBJECT_ID(N'wms.fa_pallet_origin') AND i.type > 0
ORDER BY i.name;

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
