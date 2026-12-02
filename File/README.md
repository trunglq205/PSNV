/* ============================================================================
   INDEX CUA wms.inventory_count_lines  —  CHỈ ĐỌC
   ----------------------------------------------------------------------------
   Trả lời đúng một câu: có index DUY NHẤT nào chặn hai dòng cùng
   (count_id, lot_id) không. Câu trả lời quyết định phiếu kiểm kê shipment có
   tạo được nhiều dòng cho cùng một pallet (mỗi model một dòng) hay không —
   tức có phải ALTER TABLE thêm cột model hay không.

   Bản dump trước hỏng ở mục index vì xung đột collation giữa catalog sys.* và
   collation của database. Lần này mọi chuỗi nối từ sys.* đều ép
   COLLATE DATABASE_DEFAULT.
   ========================================================================== */

SET NOCOUNT ON;
GO

SELECT  ISNULL(i.name, N'(heap)') COLLATE DATABASE_DEFAULT
      + N' | ' + i.type_desc      COLLATE DATABASE_DEFAULT
      + CASE WHEN i.is_primary_key       = 1 THEN N' | PRIMARY KEY' ELSE N'' END
      + CASE WHEN i.is_unique_constraint = 1 THEN N' | UNIQUE CONSTRAINT'
             WHEN i.is_unique            = 1 THEN N' | UNIQUE' ELSE N'' END
      + N' | KEY(' + STUFF((
            SELECT N', ' + c2.name COLLATE DATABASE_DEFAULT
                 + CASE WHEN ic2.is_descending_key = 1 THEN N' DESC' ELSE N'' END
            FROM   sys.index_columns ic2
            JOIN   sys.columns c2 ON c2.object_id = ic2.object_id
                                 AND c2.column_id = ic2.column_id
            WHERE  ic2.object_id = i.object_id
              AND  ic2.index_id  = i.index_id
              AND  ic2.is_included_column = 0
            ORDER  BY ic2.key_ordinal
            FOR XML PATH(N''), TYPE).value(N'.', N'nvarchar(max)'), 1, 2, N'') + N')'
      + ISNULL(N' | WHERE ' + i.filter_definition COLLATE DATABASE_DEFAULT, N'')
        AS [INDEX_cua_inventory_count_lines]
FROM    sys.indexes i
WHERE   i.object_id = OBJECT_ID(N'wms.inventory_count_lines')
  AND   i.type > 0
ORDER   BY i.index_id;
GO

PRINT N'';
PRINT N'-> Co dong nao UNIQUE ma KEY chua ca count_id lan lot_id  => KHONG the tao';
PRINT N'   nhieu dong cho cung mot pallet  => phai them cot model.';
PRINT N'-> Khong co dong nao nhu vay => tao duoc nhieu dong, nhung van phai can';
PRINT N'   nhac: khong co cot model thi khong biet dong nao la model nao.';
GO
