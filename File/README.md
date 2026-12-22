/* ===========================================================================
   SOI LUỒNG TNTX — chạy sau mỗi bước test để xem hệ thống đã ghi gì

   CHỈ ĐỌC, không đổi gì. Chạy được trên cả CSDL không phải _DEV.

   Cách dùng: đặt @DocNo = số phiếu đang test (vd N'RW-20261222-001'),
   hoặc để NULL để xem phiếu TNTX mới nhất.
   =========================================================================== */

SET NOCOUNT ON;

DECLARE @DocNo nvarchar(50) = NULL;   /* NULL = phieu TNTX moi nhat */

DECLARE @DocId bigint =
    (SELECT TOP 1 d.id
     FROM   wms.return_instructions d
     WHERE  d.is_deleted = 0
       AND  (@DocNo IS NULL OR d.doc_no = @DocNo)
     ORDER BY d.id DESC);

IF @DocId IS NULL
BEGIN
    PRINT N'Khong tim thay phieu nao.';
    RETURN;
END

/* --- 0. Soat SO BANG truoc khi soi du lieu --------------------------------
   File nay dung cac bang do 3 script schema tao ra. Thieu mot bang thi cau
   SELECT tuong ung se nem loi 208 va ca file dung — nen bao RO thieu cai gi
   truoc, thay vi de nguoi doc phai doan tu thong bao "Invalid object name".  */
PRINT N'=== 0. Kiem tra bang ===';

SELECT  CASE WHEN OBJECT_ID(N'wms.pallet_id_issues') IS NOT NULL THEN N'co'
             WHEN OBJECT_ID(N'wms.fa_pallet_origin') IS NOT NULL
                  THEN N'CHUA DOI TEN — chay pallet_id_cap_phat_schema.sql'
             ELSE N'KHONG CO — chay fa_flow_schema_buoc2_6.sql'
        END AS [wms.pallet_id_issues],
        CASE WHEN OBJECT_ID(N'wms.fa_back_docs') IS NOT NULL THEN N'co'
             ELSE N'KHONG CO — chay fa_back_merge_schema.sql' END AS [wms.fa_back_docs],
        CASE WHEN OBJECT_ID(N'wms.fa_serial_conversions') IS NOT NULL THEN N'co'
             ELSE N'KHONG CO — chay fa_flow_schema_buoc2_6.sql' END AS [wms.fa_serial_conversions];

IF OBJECT_ID(N'wms.pallet_id_issues') IS NULL
   OR OBJECT_ID(N'wms.fa_back_docs') IS NULL
   OR OBJECT_ID(N'wms.fa_serial_conversions') IS NULL
BEGIN
    PRINT N'';
    PRINT N'!!! Thieu bang — chay cac script schema con thieu o tren roi quay lai. !!!';
    RETURN;
END

PRINT N'   Du bang.';
PRINT N'';

DECLARE @Doc nvarchar(50) = (SELECT doc_no FROM wms.return_instructions WHERE id = @DocId);
PRINT N'=== Phieu: ' + @Doc + N' (id=' + CAST(@DocId AS nvarchar(20)) + N') ===';
PRINT N'';

/* --- 1. Phiếu ------------------------------------------------------------ */
SELECT  d.doc_no, d.goods_type, d.doc_status, d.customer,
        d.expected_date, d.created_at, d.created_by
FROM    wms.return_instructions d
WHERE   d.id = @DocId;

/* --- 2. Dòng chỉ thị ----------------------------------------------------- */
/* Bang dong KHONG co cot received_qty — so da nhan suy tu SO SERIAL,
   nen dem o day cho khop voi muc 3 ben duoi. */
SELECT  l.line_no, l.model, l.qty AS [SL chi thi],
        (SELECT COUNT(*) FROM wms.return_instruction_serials s2
         WHERE s2.doc_id = l.doc_id AND s2.model = l.model
           AND s2.is_deleted = 0) AS [SL da dang ky serial]
FROM    wms.return_instruction_lines l
WHERE   l.doc_id = @DocId AND l.is_deleted = 0
ORDER BY l.line_no;

/* --- 3. Sổ serial: đếm theo trạng thái ------------------------------------
   received = còn ở kho SCS · at_fa = đang ở FA · returned = FA đã trả về
   shipped  = đã xuất        · ng     = hỏng
   Đây là thước đo chính của cả luồng.                                       */
SELECT  s.status, COUNT(*) AS [So serial],
        MIN(s.serial_no) AS [Serial dau], MAX(s.serial_no) AS [Serial cuoi]
FROM    wms.return_instruction_serials s
WHERE   s.doc_id = @DocId AND s.is_deleted = 0
GROUP BY s.status
ORDER BY s.status;

/* --- 4. Luồng back: phiếu + lần hiện tại ---------------------------------- */
SELECT  f.id AS [back_doc_id], f.current_round,
        r.round, r.status AS [Trang thai lan],

        /* "Xin bao nhieu" KHONG phai cot cua fa_back_rounds — no suy tu
           wms.fa_back_lines. KHONG co dong nao = FA xin TOAN BO phan con o kho
           (hien ra NULL o cot nay).                                          */
        (SELECT SUM(bl.req_qty) FROM wms.fa_back_lines bl
         WHERE bl.back_doc_id = r.back_doc_id AND bl.round = r.round) AS [SL xin],
        r.requested_at, r.requested_by,
        r.fa_approved_at, r.fa_approved_by,
        r.scs_approved_at, r.scs_approved_by,
        r.delivered_at, r.cancelled_at
FROM    wms.fa_back_docs   f
LEFT JOIN wms.fa_back_rounds r ON r.back_doc_id = f.id
WHERE   f.source_type = N'return_instruction'
  AND   f.source_id   = @DocId
  AND   f.is_deleted  = 0
ORDER BY r.round;

/* --- 5. Nhật ký giao / nhận ----------------------------------------------
   handover = SCS đưa pallet ra khu Nhận hàng
   pickup   = FA đã kéo hàng đi
   return   = FA trả hàng về (mục 3 ghi tự động)                             */
SELECT  m.round, m.kind, m.lot_no, m.locator_code, m.model, m.qty,
        m.moved_at, m.moved_by
FROM    wms.fa_back_moves m
JOIN    wms.fa_back_docs  f ON f.id = m.back_doc_id
WHERE   f.source_type = N'return_instruction'
  AND   f.source_id   = @DocId
ORDER BY m.moved_at, m.id;

/* --- 6. Chuyển đổi serial (bước 4) --------------------------------------- */
SELECT  c.batch_no, c.serial_old, c.serial_new, c.model, c.created_at, c.created_by
FROM    wms.fa_serial_conversions c
JOIN    wms.fa_back_docs f ON f.id = c.back_doc_id
WHERE   f.source_type = N'return_instruction'
  AND   f.source_id   = @DocId
  AND   c.is_deleted  = 0
ORDER BY c.batch_no, c.serial_old;

/* --- 7. Sổ lệch của file chuyển đổi -------------------------------------- */
SELECT  s.batch_no, s.serial_no AS [Serial cu], s.serial_new, s.reason,
        s.found_status, s.other_doc_no, s.scanned_at
FROM    wms.fa_serial_mismatches s
WHERE   s.source_type = N'return_instruction'
  AND   s.source_id   = @DocId
  AND   s.kind        = N'conversion'
ORDER BY s.id DESC;

/* --- 8. Pallet ID đã cấp cho phiếu này ------------------------------------
   pallet_id NULL = đã in tem, hàng chưa về.
   Có giá trị     = hàng đã về và ĐÃ NỐI — điều kiện để mục 3 chạy.          */
SELECT  i.lot_no, i.kind, i.pallet_id,
        CASE WHEN i.pallet_id IS NULL THEN N'cho hang' ELSE N'da noi' END AS [Tinh trang],
        i.created_at, i.created_by
FROM    wms.pallet_id_issues i
LEFT JOIN wms.fa_back_docs f ON f.id = i.back_doc_id
WHERE   i.is_deleted = 0
  AND   (f.source_id = @DocId OR i.back_doc_id IS NULL)
ORDER BY i.created_at DESC;

/* --- 9. Pallet đang gắn với phiếu ----------------------------------------
   inspection_status là chỗ hay sai nhất: hàng rework xong phải THOÁT 'ng'
   thì mới gom vào chỉ thị xuất được.                                        */
SELECT DISTINCT
        p.pallet_id, p.disposition, p.inspection_status, p.stop_shipment,
        lo.locator_code, ar.area_code, ar.map_type
FROM    wms.return_instruction_serials s
JOIN    wms.pallets   p  ON p.id = s.pallet_id
LEFT JOIN map.locators        lo ON lo.id = p.locator_id
LEFT JOIN map.warehouse_areas ar ON ar.id = lo.area_id
WHERE   s.doc_id = @DocId AND s.is_deleted = 0
ORDER BY p.pallet_id;

PRINT N'';
PRINT N'=== Het ===';
