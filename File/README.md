/* ===========================================================================
   VÌ SAO BƯỚC 3 "SCS WH ĐƯA RA KHU NHẬN HÀNG" CHƯA TICK

   Dòng `handover` ĐÃ CÓ trong wms.fa_back_moves, nhưng màn hình đọc nó bằng
   câu khớp theo CẶP (back_doc_id, round):

       WHERE x.back_doc_id = r.back_doc_id AND x.round = r.round

   Bước 3 chỉ tick khi câu đó tìm thấy dòng. Không tick = cặp khoá LỆCH.
   Script này in thẳng hai cặp đó cạnh nhau.

   CHỈ ĐỌC.
   =========================================================================== */

SET NOCOUNT ON;

DECLARE @DocNo nvarchar(50) = N'RW-20261222-002';   /* <-- doi so phieu neu can */

DECLARE @DocId bigint =
    (SELECT TOP 1 id FROM wms.return_instructions WHERE doc_no = @DocNo);

IF @DocId IS NULL BEGIN PRINT N'Khong thay phieu ' + @DocNo; RETURN; END

PRINT N'=== ' + @DocNo + N' (doc_id=' + CAST(@DocId AS nvarchar(20)) + N') ===';
PRINT N'';

/* --- 1. Phieu back: co dong nao DA XOA MEM khong? ------------------------
   ux_fabd_source la UNIQUE nhung LOC `WHERE is_deleted = 0`, nen VAN co the
   ton tai nhieu dong cho cung mot phieu neu dong cu bi xoa mem. Cau doc chi
   lay dong is_deleted = 0; neu dong `handover` lai tro vao dong CU thi no
   khong bao gio duoc tim thay.                                              */
PRINT N'--- 1. Tat ca dong fa_back_docs cua phieu nay (ke ca da xoa mem) ---';

SELECT  f.id AS [back_doc_id], f.source_type, f.current_round, f.is_deleted,
        f.created_at
FROM    wms.fa_back_docs f
WHERE   f.source_type = N'return_instruction' AND f.source_id = @DocId
ORDER BY f.id;

/* --- 2. Cac lan (rounds) --------------------------------------------- */
PRINT N'';
PRINT N'--- 2. fa_back_rounds ---';

SELECT  r.back_doc_id, r.round, r.status
FROM    wms.fa_back_rounds r
JOIN    wms.fa_back_docs   f ON f.id = r.back_doc_id
WHERE   f.source_type = N'return_instruction' AND f.source_id = @DocId
ORDER BY r.back_doc_id, r.round;

/* --- 3. SO SANH TRUC TIEP: dong move vs dong round ----------------------
   Cot [KHOP] la cau tra loi. 'KHOP' thi buoc 3 phai tick; 'LECH' thi khong.  */
PRINT N'';
PRINT N'--- 3. Doi chieu tung dong move voi lan tuong ung ---';

SELECT  m.id AS [move_id], m.kind,
        m.back_doc_id AS [move.back_doc_id], m.round AS [move.round],
        r.back_doc_id AS [round.back_doc_id], r.round AS [round.round],
        CASE WHEN r.back_doc_id IS NULL THEN N'LECH - khong co lan nao khop'
             ELSE N'KHOP' END AS [KHOP],
        m.qty, m.locator_code, m.moved_at
FROM    wms.fa_back_moves m
LEFT JOIN wms.fa_back_rounds r
       ON r.back_doc_id = m.back_doc_id AND r.round = m.round
WHERE   m.back_doc_id IN (SELECT id FROM wms.fa_back_docs
                          WHERE source_type = N'return_instruction'
                            AND source_id = @DocId)
    OR  m.pallet_id IN (SELECT s.pallet_id FROM wms.return_instruction_serials s
                        WHERE s.doc_id = @DocId AND s.pallet_id IS NOT NULL)
ORDER BY m.moved_at, m.id;

/* --- 4. Chinh xac cau ma man hinh dung ----------------------------------
   Neu [hand_qty] ra 0 hoac [hand_at] ra NULL thi dung la buoc 3 khong tick,
   va muc 3 o tren da chi ra vi sao.                                         */
PRINT N'';
PRINT N'--- 4. Dung CHINH cau cua man hinh ---';

SELECT  r.back_doc_id, r.round,
        ISNULL(dl.hand_qty, 0) AS [HandoverQty],
        hv.at_                 AS [HandoverAt],
        hv.who                 AS [HandoverBy]
FROM    wms.fa_back_rounds r
JOIN    wms.fa_back_docs   f ON f.id = r.back_doc_id
                           AND f.source_type = N'return_instruction'
                           AND f.is_deleted  = 0
OUTER APPLY (
    SELECT SUM(CASE WHEN x.kind = N'handover' THEN x.qty ELSE 0 END) AS hand_qty
    FROM   wms.fa_back_moves x
    WHERE  x.back_doc_id = r.back_doc_id AND x.round = r.round
) dl
OUTER APPLY (
    SELECT TOP 1 x.moved_at AS at_, x.moved_by AS who
    FROM   wms.fa_back_moves x
    WHERE  x.back_doc_id = r.back_doc_id AND x.round = r.round
      AND  x.kind = N'handover'
    ORDER BY x.moved_at DESC, x.id DESC
) hv
WHERE   f.source_id = @DocId
ORDER BY r.round;

PRINT N'';
PRINT N'=== Het ===';
