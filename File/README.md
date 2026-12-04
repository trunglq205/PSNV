/* ============================================================================
   XOÁ CỘT  master.racks.is_active  VÀ  master.locator_map.is_active
   ----------------------------------------------------------------------------
   Vì sao xoá: hai cột này không mang thông tin gì.

     • racks.is_active       — chỉ được ghi (luôn = 1 lúc INSERT), KHÔNG
                               truy vấn nào đọc.
     • locator_map.is_active — ghi 1 lúc INSERT, không bao giờ đổi. Một câu
                               từng lọc theo nó, nhưng lọc theo cột không bao
                               giờ đổi thì không lọc được gì.

   Ý "còn dùng được hay không" của một ô nay nằm ở master.locators.is_active —
   cột đó GIỮ LẠI và từ bản này mới thật sự có việc: gỡ khối khỏi bản đồ thì ô
   bị tắt và không quét vào được nữa.

   ⚠ PHẢI BUNG CODE MỚI TRƯỚC KHI CHẠY SCRIPT NÀY.
   Bản code cũ còn ghi hai cột đó trong câu INSERT; xoá cột trước thì mọi thao
   tác vẽ bản đồ và tạo kệ sẽ lỗi "Invalid column name 'is_active'".
   Thứ tự đúng:  bung code  ->  chạy script này.
   Chạy ngược lại thì phần mềm hỏng cho tới khi bung code.

   CHỐT AN TOÀN: mục 2 ĐẾM số dòng đang có is_active = 0. Lẽ ra phải bằng 0 ở
   cả hai bảng — đó là cơ sở của việc xoá. Nếu có dòng khác 0 thì hai cột ĐANG
   mang thông tin thật (ai đó sửa tay, hoặc có đường ghi mà tôi chưa thấy), và
   script TỰ DỪNG, không xoá gì. Lúc đó báo lại cho tôi chứ đừng ép chạy tiếp.

   KHÔNG HOÀN TÁC ĐƯỢC. Xoá cột là mất hẳn dữ liệu cột đó. Chỉ lấy lại được
   bằng bản sao lưu. Trước khi đặt @Apply = 1 thì nên sao lưu database.

   Chạy trên DEV. Sai database thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay XOA COT, chi chay tren _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO


/* ========================================================================
   MUC 1 — Hien trang (chi doc)
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 1: Hai cot co ton tai khong';
GO

SELECT  OBJECT_SCHEMA_NAME(c.object_id) + N'.' + OBJECT_NAME(c.object_id) AS [Bang],
        c.name          AS [Cot],
        c.is_nullable   AS [ChoPhepNull],
        dc.name         AS [RangBuocMacDinh],
        dc.definition   AS [GiaTriMacDinh]
FROM    sys.columns c
LEFT JOIN sys.default_constraints dc ON dc.object_id = c.default_object_id
WHERE   c.object_id IN (OBJECT_ID(N'master.racks'), OBJECT_ID(N'master.locator_map'))
  AND   c.name = N'is_active';
GO

PRINT N'   -> Rong = da xoa roi, script nay khong con viec gi.';
GO

/* Chi muc nao dang dung cot do? Co thi phai xoa chi muc truoc, va script
   KHONG tu xoa — xoa nham mot chi muc la cham hang loat truy van khac. */
PRINT N'';
PRINT N'### Chi muc dang dung cot is_active (phai rong)';
GO

SELECT  OBJECT_SCHEMA_NAME(i.object_id) + N'.' + OBJECT_NAME(i.object_id) AS [Bang],
        i.name AS [ChiMuc]
FROM    sys.index_columns ic
JOIN    sys.indexes i ON i.object_id = ic.object_id AND i.index_id = ic.index_id
JOIN    sys.columns  c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE   ic.object_id IN (OBJECT_ID(N'master.racks'), OBJECT_ID(N'master.locator_map'))
  AND   c.name = N'is_active';
GO


/* ========================================================================
   MUC 2 — CHOT AN TOAN: cot co dang mang thong tin that khong
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Chot an toan';
GO

DECLARE @Apply bit = 0;        -- <<< dat 1 de XOA THAT. Doc ky muc 2 truoc.

DECLARE @racks0 int = 0, @map0 int = 0, @idx int = 0, @stop nvarchar(400) = NULL;

IF COL_LENGTH(N'master.racks', N'is_active') IS NOT NULL
    SELECT @racks0 = COUNT(*) FROM master.racks WHERE is_active = 0;

IF COL_LENGTH(N'master.locator_map', N'is_active') IS NOT NULL
    SELECT @map0 = COUNT(*) FROM master.locator_map WHERE is_active = 0;

SELECT  @idx = COUNT(*)
FROM    sys.index_columns ic
JOIN    sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE   ic.object_id IN (OBJECT_ID(N'master.racks'), OBJECT_ID(N'master.locator_map'))
  AND   c.name = N'is_active';

PRINT N'   master.racks       co ' + CAST(@racks0 AS nvarchar(10)) + N' dong is_active = 0 (can 0)';
PRINT N'   master.locator_map co ' + CAST(@map0   AS nvarchar(10)) + N' dong is_active = 0 (can 0)';
PRINT N'   chi muc dang dung cot: ' + CAST(@idx   AS nvarchar(10)) + N' (can 0)';

IF @racks0 > 0 OR @map0 > 0
    SET @stop = N'Co dong is_active = 0 -> cot DANG mang thong tin that. Khong xoa.';
ELSE IF @idx > 0
    SET @stop = N'Co chi muc dang dung cot -> xoa chi muc truoc (xem muc 1). Khong xoa.';


/* ========================================================================
   MUC 3 — XOA COT
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 3: Xoa cot';

IF @stop IS NOT NULL
BEGIN
    PRINT N'   DUNG: ' + @stop;
    PRINT N'   Bao lai truoc khi lam gi tiep. Khong ep chay.';
END
ELSE IF @Apply = 0
BEGIN
    PRINT N'   Chot an toan: DAT. Xoa duoc.';
    PRINT N'   @Apply = 0 -> CHI XEM, khong xoa gi. Dat @Apply = 1 (dong 92) roi chay lai.';
    PRINT N'   NHAC LAI: phai bung code moi TRUOC, va nen sao luu database.';
END
ELSE
BEGIN
    DECLARE @sql nvarchar(max) = N'', @tb sysname, @cn sysname;

    /* SQL Server khong cho xoa cot con rang buoc mac dinh bam vao no —
       phai go rang buoc truoc. Ten rang buoc do he thong tu dat nen moi
       database mot khac, khong go cung ten duoc. */
    SELECT  @sql = @sql + N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(c.object_id))
                 + N'.' + QUOTENAME(OBJECT_NAME(c.object_id))
                 + N' DROP CONSTRAINT ' + QUOTENAME(dc.name) + N';' + CHAR(10)
    FROM    sys.columns c
    JOIN    sys.default_constraints dc ON dc.object_id = c.default_object_id
    WHERE   c.object_id IN (OBJECT_ID(N'master.racks'), OBJECT_ID(N'master.locator_map'))
      AND   c.name = N'is_active';

    IF @sql <> N''
    BEGIN
        PRINT N'   Go rang buoc mac dinh:';
        PRINT @sql;
        EXEC sys.sp_executesql @sql;
    END

    IF COL_LENGTH(N'master.racks', N'is_active') IS NOT NULL
    BEGIN
        ALTER TABLE master.racks DROP COLUMN is_active;
        PRINT N'   DA XOA master.racks.is_active';
    END
    ELSE
        PRINT N'   master.racks.is_active khong con, bo qua';

    IF COL_LENGTH(N'master.locator_map', N'is_active') IS NOT NULL
    BEGIN
        ALTER TABLE master.locator_map DROP COLUMN is_active;
        PRINT N'   DA XOA master.locator_map.is_active';
    END
    ELSE
        PRINT N'   master.locator_map.is_active khong con, bo qua';
END
GO


/* ========================================================================
   MUC 4 — Xac nhan
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 4: Xac nhan';
GO

SELECT  OBJECT_SCHEMA_NAME(c.object_id) + N'.' + OBJECT_NAME(c.object_id) AS [Bang],
        c.name AS [CotConLai]
FROM    sys.columns c
WHERE   c.object_id IN (OBJECT_ID(N'master.racks'), OBJECT_ID(N'master.locator_map'))
  AND   c.name IN (N'is_active', N'is_deleted')
ORDER   BY 1, 2;
GO

PRINT N'';
PRINT N'-> Dung nhat la chi con is_deleted o ca hai bang.';
PRINT N'-> master.locators.is_active KHONG dong toi: cot do van dung, va la';
PRINT N'   thu quyet dinh mot o con quet vao duoc hay khong.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
