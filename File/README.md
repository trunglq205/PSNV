/* ============================================================================
   SOI SCHEMA + DỮ LIỆU MẪU CỦA FOSS  —  CHẠY TRÊN DB FOSS  —  CHỈ ĐỌC
   ----------------------------------------------------------------------------
   ⚠ FOSS LÀ DB PRODUCTION. Script này CHỈ ĐỌC, đã soát lại:
       · không có INSERT / UPDATE / DELETE / MERGE / CREATE / ALTER / DROP;
       · 4 lần EXEC sp_executesql đều chạy SELECT, tên bảng qua QUOTENAME;
       · chỉ đọc sys.* và SELECT TOP 5 dòng.
     Nặng nhất là hai câu TOP 5 trên bảng thật — không khoá gì lâu. Muốn chắc
     hơn nữa thì thêm WITH (NOLOCK), nhưng ở mức này không cần.

   ⚠ KHÔNG ghi dữ liệu thử vào Foss production. Xem ghi chú cuối file về cách
     dựng DB giả lập trên DEV rồi trỏ chuỗi FossDb sang đó.
   ----------------------------------------------------------------------------
   Vì sao cần: script sinh INSERT cho Foss đang dựng danh sách cột từ câu SELECT
   mà SWMS dùng để ĐỌC Foss. Câu đó chỉ nói SWMS đọc những cột nào — nó KHÔNG
   nói bảng còn cột NOT NULL nào khác. Chèn thiếu một cột bắt buộc là lỗi ngay;
   tệ hơn là chèn lọt nhưng thiếu trường mà hệ thống khác của Foss trông vào.

   Script này không ghi gì: chỉ đọc sys.* và SELECT TOP vài dòng.

   Gửi lại cho tôi kết quả của các mục 2, 3, 4 — tôi chốt câu INSERT theo đúng
   schema thật, kèm cách đánh dấu dữ liệu test vào cột an toàn.
   ========================================================================== */

SET NOCOUNT ON;
GO

/*  ↓↓↓  SỬA DÒNG NÀY nếu thử category khác  ↓↓↓
    913 _PT · 914 _MW · 915 _HP · 916 _TV · 917 _CAM · 918 _PEWVN
    110 _DECT · 210 _DP · 310 _PBX · 410 _Scanner · 510 _HDC · 610 _Faxboard  */
DECLARE @suffix nvarchar(20) = N'_MW';

DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;

PRINT N'=== DB: ' + DB_NAME() + N' ===';
PRINT N'Bang se soi: dbo.' + @tblCombine + N'  va  dbo.' + @tblProduct;
PRINT N'';

/* ══════════════════════════════════════════════════════════════════════
   1. HAI BẢNG CÓ TỒN TẠI KHÔNG
   ══════════════════════════════════════════════════════════════════════ */
SELECT  s.name + N'.' + t.name          AS [Bang],
        t.type_desc                     AS [Loai],
        p.rows                          AS [So dong]
FROM    sys.tables t
JOIN    sys.schemas s ON s.schema_id = t.schema_id
JOIN    sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE   t.name IN (@tblCombine, @tblProduct)
ORDER BY t.name;
GO

/* ══════════════════════════════════════════════════════════════════════
   2. CỘT CỦA tblPalletCombine*  —  CỘT NÀO BẮT BUỘC PHẢI CHÈN
      Đọc cột [Phai chen]: "BAT BUOC" là cột NOT NULL, không identity,
      không có DEFAULT -> câu INSERT thiếu nó là lỗi.
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;

SELECT  c.column_id                             AS [#],
        c.name                                  AS [Cot],
        ty.name
          + CASE WHEN ty.name IN (N'nvarchar', N'varchar', N'nchar', N'char')
                 THEN N'(' + CASE WHEN c.max_length = -1 THEN N'max'
                                  ELSE CAST(c.max_length / CASE WHEN ty.name LIKE N'n%' THEN 2 ELSE 1 END AS nvarchar(10))
                             END + N')'
                 WHEN ty.name IN (N'decimal', N'numeric')
                 THEN N'(' + CAST(c.precision AS nvarchar(5)) + N',' + CAST(c.scale AS nvarchar(5)) + N')'
                 ELSE N'' END                   AS [Kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END  AS [Null],
        CASE WHEN c.is_identity = 1 THEN N'IDENTITY' ELSE N'' END      AS [Identity],
        ISNULL(dc.definition, N'')              AS [Default],
        CASE WHEN c.is_nullable = 0 AND c.is_identity = 0 AND dc.definition IS NULL
             THEN N'BAT BUOC' ELSE N'' END      AS [Phai chen]
FROM    sys.columns c
JOIN    sys.types   ty ON ty.user_type_id = c.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id
                                    AND dc.parent_column_id = c.column_id
WHERE   c.object_id = OBJECT_ID(N'dbo.' + @tblCombine)
ORDER BY c.column_id;
GO

/* ══════════════════════════════════════════════════════════════════════
   3. CỘT CỦA TBLPRODUCT*
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;

SELECT  c.column_id                             AS [#],
        c.name                                  AS [Cot],
        ty.name
          + CASE WHEN ty.name IN (N'nvarchar', N'varchar', N'nchar', N'char')
                 THEN N'(' + CASE WHEN c.max_length = -1 THEN N'max'
                                  ELSE CAST(c.max_length / CASE WHEN ty.name LIKE N'n%' THEN 2 ELSE 1 END AS nvarchar(10))
                             END + N')'
                 WHEN ty.name IN (N'decimal', N'numeric')
                 THEN N'(' + CAST(c.precision AS nvarchar(5)) + N',' + CAST(c.scale AS nvarchar(5)) + N')'
                 ELSE N'' END                   AS [Kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END  AS [Null],
        CASE WHEN c.is_identity = 1 THEN N'IDENTITY' ELSE N'' END      AS [Identity],
        ISNULL(dc.definition, N'')              AS [Default],
        CASE WHEN c.is_nullable = 0 AND c.is_identity = 0 AND dc.definition IS NULL
             THEN N'BAT BUOC' ELSE N'' END      AS [Phai chen]
FROM    sys.columns c
JOIN    sys.types   ty ON ty.user_type_id = c.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id
                                    AND dc.parent_column_id = c.column_id
WHERE   c.object_id = OBJECT_ID(N'dbo.' + @tblProduct)
ORDER BY c.column_id;
GO

/* ══════════════════════════════════════════════════════════════════════
   4. RÀNG BUỘC + CHỈ MỤC DUY NHẤT
      Cần biết để không chèn trùng khoá, và để biết cột nào bị CHECK ép giá trị.
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;

SELECT  OBJECT_NAME(i.object_id)    AS [Bang],
        i.name                      AS [Chi muc],
        CASE WHEN i.is_primary_key = 1 THEN N'PK'
             WHEN i.is_unique = 1 THEN N'UNIQUE' ELSE N'' END AS [Loai],
        STRING_AGG(c.name, N', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS [Cot]
FROM    sys.indexes i
JOIN    sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN    sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE   i.object_id IN (OBJECT_ID(N'dbo.' + @tblCombine), OBJECT_ID(N'dbo.' + @tblProduct))
  AND   i.type > 0 AND ic.is_included_column = 0
GROUP BY i.object_id, i.name, i.is_primary_key, i.is_unique
ORDER BY [Bang], [Chi muc];

SELECT  OBJECT_NAME(cc.parent_object_id) AS [Bang],
        cc.name                          AS [Rang buoc CHECK],
        cc.definition                    AS [Noi dung]
FROM    sys.check_constraints cc
WHERE   cc.parent_object_id IN (OBJECT_ID(N'dbo.' + @tblCombine), OBJECT_ID(N'dbo.' + @tblProduct))
ORDER BY [Bang], cc.name;
GO

/* ══════════════════════════════════════════════════════════════════════
   5. DỮ LIỆU MẪU — một pallet THẬT gần đây, để bắt chước cho giống
      Xem các cột mà SWMS không đọc tới đang mang giá trị gì.
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;
DECLARE @sql nvarchar(max);

/* Chọn pallet thật mới nhất có từ 5 dòng trở lên */
SET @sql = N'
SELECT TOP 1 @pal = Source_pallet
FROM   dbo.' + QUOTENAME(@tblCombine) + N'
WHERE  Status = 0 AND Source_pallet IS NOT NULL
GROUP BY Source_pallet
HAVING COUNT(*) >= 5
ORDER BY MAX(dShrinkDate) DESC;';

DECLARE @pal nvarchar(100);
EXEC sp_executesql @sql, N'@pal nvarchar(100) OUTPUT', @pal = @pal OUTPUT;

IF @pal IS NULL
    PRINT N'  ! Khong tim thay pallet that nao trong ' + @tblCombine + N' de lam mau.';
ELSE
BEGIN
    PRINT N'5. Pallet that dung lam mau: ' + @pal;
    SET @sql = N'SELECT TOP 5 * FROM dbo.' + QUOTENAME(@tblCombine)
             + N' WHERE Source_pallet = @p ORDER BY SERIAL_OUTER, sSerialNo;';
    EXEC sp_executesql @sql, N'@p nvarchar(100)', @p = @pal;
END
GO

/* ══════════════════════════════════════════════════════════════════════
   6. DỮ LIỆU MẪU — TBLPRODUCT của chính mấy serial đó
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;
DECLARE @sql nvarchar(max);

SET @sql = N'
SELECT TOP 5 t.*
FROM   dbo.' + QUOTENAME(@tblProduct) + N' t
WHERE  EXISTS (SELECT 1 FROM dbo.' + QUOTENAME(@tblCombine) + N' pc
               WHERE pc.sSerialNo = t.STR_SERIAL
                 AND pc.sModelNo  = t.STR_PROCESS_FACTORY
                 AND pc.Status    = 0)
ORDER BY t.TMR_DATE DESC;';

EXEC sp_executesql @sql;
GO

/* ══════════════════════════════════════════════════════════════════════
   7. CÁC GIÁ TRỊ STATUS_FA ĐANG CÓ THẬT
      Để biết mã nào Foss thực sự dùng, thay vì tin bảng ánh xạ trong code.
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;
DECLARE @sql nvarchar(max);

SET @sql = N'
SELECT   t.STATUS_FA          AS [STATUS_FA],
         COUNT(*)             AS [So dong],
         MIN(t.TMR_DATE)      AS [Som nhat],
         MAX(t.TMR_DATE)      AS [Moi nhat]
FROM     dbo.' + QUOTENAME(@tblProduct) + N' t
GROUP BY t.STATUS_FA
ORDER BY t.STATUS_FA;';

EXEC sp_executesql @sql;
GO

/* ══════════════════════════════════════════════════════════════════════
   8. CỘT NÀO DÙNG ĐƯỢC ĐỂ ĐÁNH DẤU "DỮ LIỆU TEST"
      Liệt kê cột chữ mà SWMS KHÔNG đọc tới -> ghi dấu vào đó thì không
      làm lệch nghiệp vụ. SWMS chỉ đọc:
        tblPalletCombine* : Source_pallet, SERIAL_OUTER, sModelNo, sSerialNo,
                            dShrinkDate, dShrinkBy, Status
        TBLPRODUCT*       : STR_SERIAL, STR_PROCESS_FACTORY, STATUS_FA,
                            COD_SCALE_NO, LOT_NAME, TMR_DATE
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @suffix nvarchar(20) = N'_MW';   -- khớp phần trên
DECLARE @tblCombine sysname = N'tblPalletCombine' + @suffix;
DECLARE @tblProduct sysname = N'TBLPRODUCT' + @suffix;

SELECT  OBJECT_NAME(c.object_id) AS [Bang],
        c.name                   AS [Cot chu SWMS khong doc],
        ty.name + N'(' + CASE WHEN c.max_length = -1 THEN N'max'
                              ELSE CAST(c.max_length / CASE WHEN ty.name LIKE N'n%' THEN 2 ELSE 1 END AS nvarchar(10))
                         END + N')' AS [Kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END AS [Null]
FROM    sys.columns c
JOIN    sys.types ty ON ty.user_type_id = c.user_type_id
WHERE   c.object_id IN (OBJECT_ID(N'dbo.' + @tblCombine), OBJECT_ID(N'dbo.' + @tblProduct))
  AND   ty.name IN (N'nvarchar', N'varchar', N'nchar', N'char')
  AND   c.name NOT IN (N'Source_pallet', N'SERIAL_OUTER', N'sModelNo', N'sSerialNo',
                       N'dShrinkBy', N'STR_SERIAL', N'STR_PROCESS_FACTORY',
                       N'COD_SCALE_NO', N'LOT_NAME')
ORDER BY [Bang], c.column_id;

PRINT N'';
PRINT N'=== GUI LAI CHO TOI ===';
PRINT N'Muc 2, 3, 4 va 8 la quan trong nhat. Muc 5, 6 cho toi thay cac cot';
PRINT N'SWMS khong doc dang mang gia tri gi de bat chuoc cho giong.';
PRINT N'';
PRINT N'=== KHONG GHI DU LIEU THU VAO DAY ===';
PRINT N'Foss la production. Duong sach hon:';
PRINT N'  1. Tao DB gia lap tren may DEV, vi du FOSS_STUB_DEV, chi voi 2 bang';
PRINT N'     ma SWMS doc toi (tblPalletCombine_* va TBLPRODUCT_*).';
PRINT N'  2. Doi chuoi ket noi FossDb cua ban API DEV sang DB gia lap do.';
PRINT N'  3. Ghi du lieu thu thoai mai trong do; Foss that khong bi dung toi.';
PRINT N'Bang gia lap chi can dung cac cot SWMS doc:';
PRINT N'  tblPalletCombine_* : Source_pallet, SERIAL_OUTER, sModelNo, sSerialNo,';
PRINT N'                       dShrinkDate, dShrinkBy, Status';
PRINT N'  TBLPRODUCT_*       : STR_SERIAL, STR_PROCESS_FACTORY, STATUS_FA,';
PRINT N'                       COD_SCALE_NO, LOT_NAME, TMR_DATE';
GO
