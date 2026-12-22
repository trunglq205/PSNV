DECLARE @lotNo nvarchar(50) = N'914261222003';
DECLARE @docNo nvarchar(50) = N'RW-20261222-002';

DECLARE @palId  bigint = (SELECT p.id FROM wms.pallets p
                          WHERE RTRIM(p.pallet_id) = @lotNo AND p.is_deleted = 0);
DECLARE @docId  bigint = (SELECT d.id FROM wms.return_instructions d
                          WHERE d.doc_no = @docNo AND d.is_deleted = 0);
DECLARE @backId bigint = (SELECT f.id FROM wms.fa_back_docs f
                          WHERE f.source_type = N'return_instruction'
                            AND f.source_id = @docId AND f.is_deleted = 0);

/* 1. Serial dang nam tren pallet + cong chan danh gia the nao */
SELECT   bl.serial_no   AS [Serial tren pallet],
         bl.model       AS [Model],
         CASE
           WHEN EXISTS (SELECT 1 FROM wms.fa_serial_conversions c
                        WHERE c.back_doc_id = @backId AND c.is_deleted = 0
                          AND c.serial_new = bl.serial_no)
                THEN N'HOP LE — co trong file chuyen doi'
           WHEN EXISTS (SELECT 1 FROM wms.return_instruction_serials s
                        WHERE s.doc_id = @docId AND s.is_deleted = 0
                          AND s.status = N'at_fa' AND s.serial_no = bl.serial_no)
                THEN N'HOP LE — serial cua phieu con o at_fa'
           ELSE N'KHONG HOP LE -> se bi chan'
         END            AS [Cong chan danh gia]
FROM     wms.box_lines bl
JOIN     wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
WHERE    b.lot_id = @palId AND bl.is_deleted = 0
ORDER BY bl.serial_no;

/* 2. File chuyen doi cua phieu */
SELECT   c.batch_no AS [Luot], c.serial_old AS [Serial cu],
         c.serial_new AS [Serial moi], c.model AS [Model], c.created_by AS [Nguoi nap]
FROM     wms.fa_serial_conversions c
WHERE    c.back_doc_id = @backId AND c.is_deleted = 0
ORDER BY c.batch_no, c.id;

/* 3. So serial cua phieu, theo trang thai */
SELECT   s.status AS [Trang thai], COUNT(*) AS [SL],
         STRING_AGG(CONVERT(nvarchar(100), s.serial_no), N', ') AS [Serial]
FROM     wms.return_instruction_serials s
WHERE    s.doc_id = @docId AND s.is_deleted = 0
GROUP BY s.status;
