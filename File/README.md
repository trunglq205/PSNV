/* ============================================================================
   SOI VÌ SAO CỘT "SL" BẰNG 0 TRONG DIALOG DỪNG XUẤT HÀNG
   ----------------------------------------------------------------------------
   CHỈ ĐỌC. Không có một lệnh ghi nào, nên chạy được cả trên production.
   Vì thế script này CỐ Ý không có chốt chặn _DEV như các script ghi khác.
   (Lệnh INSERT/UPDATE duy nhất xuất hiện bên dưới nằm TRONG CHÚ THÍCH.)

   Cột SL đọc wms.fa_back_moves.qty. Với luồng DỪNG XUẤT HÀNG, qty được tính
   bằng câu này lúc ghi sổ giao hàng (FaBackRepository.HandoverOnMoveAsync):

       INSERT INTO wms.fa_back_moves (... model, qty ...)
       SELECT ..., v.model, SUM(v.qty)
       FROM   wms.v_box_qty v
       JOIN   wms.stop_shipments d ON d.id = @docId
       WHERE  v.lot_id = @palletId
         AND  (   (d.scope_type = N'model'    AND v.model   = d.scope_value)
               OR (d.scope_type = N'lot_name' AND EXISTS (... b.lot_name = d.scope_value)) )
       GROUP BY v.model;

   Nếu câu đó chèn 0 dòng thì một nhánh dự phòng ghi MỘT dòng với qty = 0.
   Vậy SL = 0 nghĩa là: tại thời điểm ghi sổ, KHÔNG model nào trên pallet khớp
   phạm vi của phiếu. Bốn mục dưới đây tách từng vế ra để biết vế nào trượt.
   ========================================================================== */

SET NOCOUNT ON;

/* ---------------------------------------------------------------------------
   MỤC 1 — Các dòng giao nhận của phiếu DỪNG XUẤT đang có SL = 0.
   Đây đúng là những dòng anh đang nhìn thấy trên màn.
   --------------------------------------------------------------------------- */
PRINT N'=== MUC 1: dong fa_back_moves cua phieu STOP co qty = 0 ===';

SELECT  TOP 50
        m.id            AS [MoveId],
        s.doc_no        AS [Phieu],
        s.scope_type    AS [LoaiPhamVi],
        s.scope_value   AS [GiaTriPhamVi],
        m.round         AS [Lan],
        m.kind          AS [Buoc],
        m.pallet_id     AS [PalletId],
        m.lot_no        AS [PalletCode],
        m.model         AS [ModelGhiTrenDong],
        m.qty           AS [SL_dang_hien],
        m.moved_at      AS [Luc],
        m.moved_by      AS [Nguoi]
FROM    wms.fa_back_moves m
JOIN    wms.fa_back_docs  f ON f.id = m.back_doc_id
JOIN    wms.stop_shipments s ON s.id = f.source_id
WHERE   f.source_type = N'stop_shipment'
  AND   f.is_deleted  = 0
  AND   m.qty = 0
ORDER BY m.moved_at DESC;

/* ---------------------------------------------------------------------------
   MỤC 2 — Với CHÍNH những pallet đó, tính LẠI đúng phép tính của lúc ghi sổ.

   Ba con số, đọc theo thứ tự:
     · TongQtyTrenPallet  : tổng SL thực sự đang nằm trên pallet (mọi model)
     · QtyKhopPhamVi      : phần khớp phạm vi của phiếu — ĐÂY là con số lẽ ra
                            phải nằm ở cột SL
     · SoModelKhop        : có bao nhiêu model khớp phạm vi

   Cách đọc:
     · TongQtyTrenPallet = 0
         -> pallet đang RỖNG theo wms.v_box_qty. Hàng đã bị rút khỏi pallet
            (tách/gộp/xuất) SAU khi ghi sổ, hoặc thùng chưa về qua Foss.
     · TongQtyTrenPallet > 0 nhưng QtyKhopPhamVi = 0
         -> pallet CÓ hàng nhưng KHÔNG model nào khớp scope_value. So cột
            ModelTrenPallet ở mục 3 với GiaTriPhamVi ở mục 1: thường là lệch
            khoảng trắng, lệch hoa thường, hoặc phiếu lập theo lot_name mà
            thùng lại không mang lot_name đó.
     · QtyKhopPhamVi > 0 (tức là BÂY GIỜ tính ra số dương)
         -> lúc GHI SỔ thì chưa khớp, nay mới khớp. Nghĩa là thứ tự nghiệp vụ
            sai: sổ được ghi trước khi hàng kịp về pallet.
   --------------------------------------------------------------------------- */
PRINT N'';
PRINT N'=== MUC 2: tinh lai dung phep tinh cua luc ghi so ===';

;WITH loi AS (
    SELECT DISTINCT m.pallet_id, f.source_id AS stop_id
    FROM   wms.fa_back_moves m
    JOIN   wms.fa_back_docs  f ON f.id = m.back_doc_id
    WHERE  f.source_type = N'stop_shipment'
      AND  f.is_deleted  = 0
      AND  m.qty = 0
)
SELECT  s.doc_no        AS [Phieu],
        s.scope_type    AS [LoaiPhamVi],
        s.scope_value   AS [GiaTriPhamVi],
        p.pallet_id     AS [PalletCode],
        loi.pallet_id   AS [PalletId],

        ISNULL((SELECT SUM(v.qty) FROM wms.v_box_qty v
                WHERE v.lot_id = loi.pallet_id), 0)         AS [TongQtyTrenPallet],

        ISNULL((SELECT SUM(v.qty)
                FROM   wms.v_box_qty v
                WHERE  v.lot_id = loi.pallet_id
                  AND  (   (s.scope_type = N'model'
                            AND v.model = s.scope_value)
                        OR (s.scope_type = N'lot_name'
                            AND EXISTS (SELECT 1 FROM wms.boxes b
                                        WHERE b.id = v.box_id
                                          AND b.is_deleted = 0
                                          AND b.lot_name = s.scope_value))) ), 0)
                                                            AS [QtyKhopPhamVi],

        (SELECT COUNT(DISTINCT v.model)
         FROM   wms.v_box_qty v
         WHERE  v.lot_id = loi.pallet_id
           AND  (   (s.scope_type = N'model' AND v.model = s.scope_value)
                 OR (s.scope_type = N'lot_name'
                     AND EXISTS (SELECT 1 FROM wms.boxes b
                                 WHERE b.id = v.box_id AND b.is_deleted = 0
                                   AND b.lot_name = s.scope_value))) )
                                                            AS [SoModelKhop]
FROM    loi
JOIN    wms.stop_shipments s ON s.id = loi.stop_id
LEFT JOIN wms.pallets p ON p.id = loi.pallet_id
ORDER BY s.doc_no, p.pallet_id;

/* ---------------------------------------------------------------------------
   MỤC 3 — Pallet đó đang chứa những model nào, SL bao nhiêu.

   Đặt cạnh GiaTriPhamVi ở mục 1 để soi bằng mắt. Cột DaiChuoi in độ dài chuỗi:
   hai model trông y hệt nhau mà độ dài khác nhau tức là có khoảng trắng thừa —
   thủ phạm kinh điển của kiểu "nhìn thì khớp mà máy bảo không".
   --------------------------------------------------------------------------- */
PRINT N'';
PRINT N'=== MUC 3: pallet do dang chua model nao ===';

;WITH loi AS (
    SELECT DISTINCT m.pallet_id, f.source_id AS stop_id
    FROM   wms.fa_back_moves m
    JOIN   wms.fa_back_docs  f ON f.id = m.back_doc_id
    WHERE  f.source_type = N'stop_shipment'
      AND  f.is_deleted  = 0
      AND  m.qty = 0
)
SELECT  s.doc_no                        AS [Phieu],
        p.pallet_id                     AS [PalletCode],
        v.model                         AS [ModelTrenPallet],
        LEN(v.model)                    AS [DaiChuoi],
        LEN(s.scope_value)              AS [DaiChuoiPhamVi],
        SUM(v.qty)                      AS [Qty],
        COUNT(*)                        AS [SoDongBox]
FROM    loi
JOIN    wms.stop_shipments s ON s.id = loi.stop_id
LEFT JOIN wms.pallets p ON p.id = loi.pallet_id
JOIN    wms.v_box_qty v ON v.lot_id = loi.pallet_id
GROUP BY s.doc_no, p.pallet_id, v.model, s.scope_value
ORDER BY s.doc_no, p.pallet_id, v.model;

/* ---------------------------------------------------------------------------
   MỤC 4 — Đối chứng: dòng của phiếu stop có SL > 0.

   Rỗng tức là lỗi xảy ra với MỌI lượt -> nằm ở chính luật ghi sổ.
   Có dòng thì so với mục 2 để tìm điểm khác nhau giữa lượt đúng và lượt sai.
   --------------------------------------------------------------------------- */
PRINT N'';
PRINT N'=== MUC 4: doi chung — dong cua phieu stop co qty > 0 ===';

SELECT  TOP 20
        s.doc_no    AS [Phieu],
        m.round     AS [Lan],
        m.kind      AS [Buoc],
        m.lot_no    AS [PalletCode],
        m.model     AS [Model],
        m.qty       AS [SL],
        m.moved_at  AS [Luc]
FROM    wms.fa_back_moves m
JOIN    wms.fa_back_docs  f ON f.id = m.back_doc_id
JOIN    wms.stop_shipments s ON s.id = f.source_id
WHERE   f.source_type = N'stop_shipment'
  AND   f.is_deleted  = 0
  AND   m.qty > 0
ORDER BY m.moved_at DESC;

PRINT N'';
PRINT N'=== XONG. Gui lai ket qua 4 muc, toi chi dung cho sua. ===';
