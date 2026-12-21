/* ============================================================================
   DUMP TOÀN BỘ SCHEMA HIỆN TẠI  —  CHỈ ĐỌC
   ----------------------------------------------------------------------------
   Vì sao cần: bản dump schema tôi đang có là của 2026-10-28. Từ đó tới giờ
   schema đã đổi, và tôi đã đoán sai tên cột hai lần (shipment_instruction_pallets
   dùng line_id chứ không phải si_line_id; _boxes không có cột qty). Đoán tiếp
   chỉ tốn thêm vòng chạy lỗi.

   Mỗi mục in ra MỘT cột text để dán lại cho gọn. Trong SSMS nên bật
   "Results To Text" (Ctrl+T) rồi chạy, hoặc "Save Results As..." ra file .txt
   và gửi file — dễ hơn dán.

   An toàn: không INSERT / UPDATE / DELETE / ALTER / DROP / EXEC. Chỉ đọc sys.*.
   Mặc định chặn chạy ngoài _DEV; chạy trên DB khác thì đặt @AllowNonDev = 1
   (script chỉ đọc nên không hại gì, nhưng phải cố ý bật).

   Mỗi mục một batch (GO) — một mục hỏng không làm chết các mục còn lại.
   ========================================================================== */

SET NOCOUNT ON;
GO

DECLARE @AllowNonDev bit = 0;        -- đặt 1 để chạy trên DB không phải _DEV

DECLARE @db sysname = DB_NAME();

IF RIGHT(@db, 4) <> N'_DEV' AND @AllowNonDev = 0
BEGIN
    RAISERROR(N'DUNG: dang o [%s]. Dat @AllowNonDev = 1 neu co y chay o day.',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

PRINT N'===== SCHEMA DUMP: ' + DB_NAME() + N' @ '
    + CONVERT(nvarchar(19), SYSDATETIME(), 126) + N' =====';
GO


/* ===== 1. CỘT CỦA MỌI BẢNG ============================================== */
PRINT N'';
PRINT N'===== 1. COLUMNS =====';
GO

SELECT  s.name + N'.' + o.name + N' | '
      + RIGHT(N'000' + CAST(c.column_id AS nvarchar(3)), 3) + N' | '
      + c.name + N' | '
      + t.name
      + CASE WHEN t.name IN (N'char', N'varchar', N'nchar', N'nvarchar', N'binary', N'varbinary')
             THEN N'(' + CASE WHEN c.max_length = -1 THEN N'max'
                              WHEN t.name IN (N'nchar', N'nvarchar') THEN CAST(c.max_length / 2 AS nvarchar(10))
                              ELSE CAST(c.max_length AS nvarchar(10)) END + N')'
             WHEN t.name IN (N'decimal', N'numeric')
             THEN N'(' + CAST(c.precision AS nvarchar(5)) + N',' + CAST(c.scale AS nvarchar(5)) + N')'
             ELSE N'' END + N' | '
      + CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END
      + CASE WHEN c.is_identity = 1 THEN N' | IDENTITY' ELSE N'' END
      + CASE WHEN c.is_computed = 1 THEN N' | COMPUTED' ELSE N'' END
      + ISNULL(N' | DEFAULT ' + OBJECT_DEFINITION(c.default_object_id), N'')
        AS [COLUMNS]
FROM        sys.columns c
JOIN        sys.objects o ON o.object_id = c.object_id
JOIN        sys.schemas s ON s.schema_id = o.schema_id
JOIN        sys.types   t ON t.user_type_id = c.user_type_id
WHERE   o.type = N'U'
ORDER   BY s.name, o.name, c.column_id;
GO


/* ===== 2. CHECK CONSTRAINT ============================================== */
PRINT N'';
PRINT N'===== 2. CHECK CONSTRAINTS =====';
GO

SELECT  s.name + N'.' + o.name + N' | ' + cc.name + N' | '
      + CASE WHEN cc.is_disabled = 1 THEN N'DISABLED | ' ELSE N'' END
      + CASE WHEN cc.is_not_trusted = 1 THEN N'NOT TRUSTED | ' ELSE N'' END
      + cc.definition AS [CHECKS]
FROM        sys.check_constraints cc
JOIN        sys.objects o ON o.object_id = cc.parent_object_id
JOIN        sys.schemas s ON s.schema_id = o.schema_id
ORDER   BY s.name, o.name, cc.name;
GO


/* ===== 3. INDEX + KHOÁ ================================================== */
PRINT N'';
PRINT N'===== 3. INDEXES =====';
GO

SELECT  s.name COLLATE DATABASE_DEFAULT + N'.' + o.name COLLATE DATABASE_DEFAULT + N' | ' + ISNULL(i.name COLLATE DATABASE_DEFAULT, N'(heap)') + N' | '
      + i.type_desc COLLATE DATABASE_DEFAULT
      + CASE WHEN i.is_primary_key = 1 THEN N' | PK' ELSE N'' END
      + CASE WHEN i.is_unique_constraint = 1 THEN N' | UQ-CONSTRAINT'
             WHEN i.is_unique = 1 THEN N' | UNIQUE' ELSE N'' END
      + N' | KEY(' + STUFF((
            SELECT N', ' + c2.name COLLATE DATABASE_DEFAULT + CASE WHEN ic2.is_descending_key = 1 THEN N' DESC' ELSE N'' END
            FROM   sys.index_columns ic2
            JOIN   sys.columns c2 ON c2.object_id = ic2.object_id AND c2.column_id = ic2.column_id
            WHERE  ic2.object_id = i.object_id AND ic2.index_id = i.index_id
              AND  ic2.is_included_column = 0
            ORDER  BY ic2.key_ordinal
            FOR XML PATH(N''), TYPE).value(N'.', N'nvarchar(max)'), 1, 2, N'') + N')'
      + ISNULL(N' | INCLUDE(' + STUFF((
            SELECT N', ' + c3.name COLLATE DATABASE_DEFAULT
            FROM   sys.index_columns ic3
            JOIN   sys.columns c3 ON c3.object_id = ic3.object_id AND c3.column_id = ic3.column_id
            WHERE  ic3.object_id = i.object_id AND ic3.index_id = i.index_id
              AND  ic3.is_included_column = 1
            ORDER  BY ic3.index_column_id
            FOR XML PATH(N''), TYPE).value(N'.', N'nvarchar(max)'), 1, 2, N'') + N')', N'')
      + ISNULL(N' | WHERE ' + i.filter_definition COLLATE DATABASE_DEFAULT, N'') AS [INDEXES]
FROM        sys.indexes i
JOIN        sys.objects o ON o.object_id = i.object_id
JOIN        sys.schemas s ON s.schema_id = o.schema_id
WHERE   o.type = N'U' AND i.type > 0
ORDER   BY s.name, o.name, i.index_id;
GO


/* ===== 4. KHOÁ NGOẠI =================================================== */
PRINT N'';
PRINT N'===== 4. FOREIGN KEYS =====';
GO

SELECT  s.name COLLATE DATABASE_DEFAULT + N'.' + o.name COLLATE DATABASE_DEFAULT + N' | ' + fk.name COLLATE DATABASE_DEFAULT + N' | ('
      + STUFF((SELECT N', ' + pc.name COLLATE DATABASE_DEFAULT
               FROM   sys.foreign_key_columns fkc2
               JOIN   sys.columns pc ON pc.object_id = fkc2.parent_object_id
                                    AND pc.column_id = fkc2.parent_column_id
               WHERE  fkc2.constraint_object_id = fk.object_id
               ORDER  BY fkc2.constraint_column_id
               FOR XML PATH(N''), TYPE).value(N'.', N'nvarchar(max)'), 1, 2, N'')
      + N') -> ' + rs.name COLLATE DATABASE_DEFAULT + N'.' + ro.name COLLATE DATABASE_DEFAULT + N'('
      + STUFF((SELECT N', ' + rc.name COLLATE DATABASE_DEFAULT
               FROM   sys.foreign_key_columns fkc3
               JOIN   sys.columns rc ON rc.object_id = fkc3.referenced_object_id
                                    AND rc.column_id = fkc3.referenced_column_id
               WHERE  fkc3.constraint_object_id = fk.object_id
               ORDER  BY fkc3.constraint_column_id
               FOR XML PATH(N''), TYPE).value(N'.', N'nvarchar(max)'), 1, 2, N'')
      + N')'
      + CASE WHEN fk.delete_referential_action > 0
             THEN N' | ON DELETE ' + fk.delete_referential_action_desc COLLATE DATABASE_DEFAULT ELSE N'' END
        AS [FOREIGN_KEYS]
FROM        sys.foreign_keys fk
JOIN        sys.objects o  ON o.object_id  = fk.parent_object_id
JOIN        sys.schemas s  ON s.schema_id  = o.schema_id
JOIN        sys.objects ro ON ro.object_id = fk.referenced_object_id
JOIN        sys.schemas rs ON rs.schema_id = ro.schema_id
ORDER   BY s.name, o.name, fk.name;
GO


/* ===== 5. PROCEDURE / FUNCTION / VIEW / TRIGGER ========================= */
PRINT N'';
PRINT N'===== 5. PROGRAMMABILITY =====';
GO

SELECT  s.name COLLATE DATABASE_DEFAULT + N'.' + o.name COLLATE DATABASE_DEFAULT + N' | ' + o.type_desc COLLATE DATABASE_DEFAULT
      + N' | sua lan cuoi ' + CONVERT(nvarchar(19), o.modify_date, 120)
      + N' | ' + CAST(ISNULL(LEN(m.definition COLLATE DATABASE_DEFAULT), 0) AS nvarchar(10)) + N' ky tu'
        AS [PROGRAMMABILITY]
FROM        sys.objects o
JOIN        sys.schemas s ON s.schema_id = o.schema_id
LEFT JOIN   sys.sql_modules m ON m.object_id = o.object_id
WHERE   o.type IN (N'P', N'FN', N'IF', N'TF', N'V', N'TR')
ORDER   BY o.type_desc, s.name, o.name;
GO


/* ===== 6. SỐ DÒNG MỖI BẢNG ============================================= */
PRINT N'';
PRINT N'===== 6. ROW COUNTS =====';
GO

SELECT  s.name + N'.' + o.name + N' | '
      + CAST(SUM(p.rows) AS nvarchar(20)) + N' dong' AS [ROW_COUNTS]
FROM        sys.partitions p
JOIN        sys.objects o ON o.object_id = p.object_id
JOIN        sys.schemas s ON s.schema_id = o.schema_id
WHERE   o.type = N'U' AND p.index_id IN (0, 1)
GROUP   BY s.name, o.name
ORDER   BY SUM(p.rows) DESC;
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'===== HET =====';
GO
