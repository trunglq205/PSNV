/* ============================================================================
   SOI: VÌ SAO DANH SÁCH "FA NHẬN HÀNG" TRÊN PDA (TAB DỪNG XUẤT)
        HIỆN THIẾU PALLET SO VỚI SỐ FA ĐÃ TÍCH
   ----------------------------------------------------------------------------
   CHỈ ĐỌC — không có câu ghi nào, chạy được trên mọi DB kể cả production.

   Script này dựng lại ĐÚNG 6 cổng lọc của nhánh Dừng xuất trong
   FaBackRepository.GetFaWaitingAllAsync (bản hiện tại anh Gnurt vừa gửi),
   rồi soi từng pallet FA đã tích xem nó rụng ở cổng nào.

   Sáu cổng, theo đúng thứ tự trong câu truy vấn:
     G1  p.is_deleted = 0
     G2  p.locator_id IS NOT NULL
     G3  ô đang đứng thuộc khu có map_type = 'receiving'   <-- hay rụng ở đây
     G4  khớp phạm vi phiếu VÀ chưa được gỡ lệnh dừng
     G5  nằm trong danh sách FA đã tích ở lượt hiện tại
     G6  chưa có dòng pickup (FA chưa lấy)
   Thiếu BẤT KỲ cổng nào là pallet không hiện trên PDA.
============================================================================ */

SET NOCOUNT ON;

DECLARE @docNo NVARCHAR(50) = N'STOP-20261226-002';   -- đổi số phiếu ở đây

DECLARE @stopId BIGINT, @backDocId BIGINT, @round INT;

SELECT @stopId = s.id
FROM   wms.stop_shipments s
WHERE  s.doc_no = @docNo AND s.is_deleted = 0;

IF @stopId IS NULL
BEGIN
    SELECT N'KHONG TIM THAY PHIEU' AS [ketqua], @docNo AS [doc_no];
    RETURN;
END;

SELECT @backDocId = f.id, @round = f.current_round
FROM   wms.fa_back_docs f
WHERE  f.source_type = N'stop_shipment'
  AND  f.source_id   = @stopId
  AND  f.is_deleted  = 0;

/* ---- 1. Đầu phiếu + trạng thái lượt ------------------------------------
   PDA chỉ liệt khi lượt hiện tại có status = 'scs_approved'. Nếu cột
   [[PDA_CO_LIET_GI_KHONG]] = KHONG thì không pallet nào hiện, và mọi phần
   bên dưới chỉ còn ý nghĩa tham khảo.                                      */
SELECT  N'1. DAU PHIEU' AS [muc],
        s.doc_no, s.doc_status, s.scope_type, s.scope_value,
        @backDocId        AS [back_doc_id],
        @round            AS [luot_hien_tai],
        r.status          AS [trang_thai_luot],
        CASE WHEN r.status = N'scs_approved' THEN N'CO' ELSE N'KHONG' END
                          AS [PDA_CO_LIET_GI_KHONG]
FROM    wms.stop_shipments s
LEFT JOIN wms.fa_back_rounds r
       ON r.back_doc_id = @backDocId AND r.round = @round
WHERE   s.id = @stopId;

/* ---- 2. FA đã tích bao nhiêu con ở lượt này ---------------------------- */
SELECT  N'2. SO CON FA DA TICH' AS [muc],
        COUNT(*) AS [so_con_da_tich]
FROM    wms.fa_back_req_pallets rq
WHERE   rq.back_doc_id = @backDocId
  AND   rq.round_no    = @round;

/* ---- 3. SOI TỪNG CON FA ĐÃ TÍCH — rụng ở cổng nào ---------------------- */
SELECT  N'3. SOI TUNG CON' AS [muc],
        RTRIM(p.pallet_id)              AS [pallet_id],
        ISNULL(l.locator_code, N'(chua gan vi tri)') AS [o_dang_dung],
        ISNULL(a.area_code,   N'-')     AS [khu],
        ISNULL(a.map_type,    N'-')     AS [map_type],

        CASE WHEN p.is_deleted = 0        THEN N'dat' ELSE N'RUNG' END AS [G1_chua_xoa],
        CASE WHEN p.locator_id IS NOT NULL THEN N'dat' ELSE N'RUNG' END AS [G2_co_vi_tri],
        CASE WHEN a.map_type = N'receiving' THEN N'dat' ELSE N'RUNG' END AS [G3_o_khu_nhan_hang],

        CASE WHEN (   (s.scope_type = N'model'
                       AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                                   WHERE v.lot_id = p.id AND v.model = s.scope_value))
                   OR (s.scope_type = N'lot_name'
                       AND EXISTS (SELECT 1 FROM wms.boxes b
                                   WHERE b.lot_id = p.id AND b.is_deleted = 0
                                     AND b.lot_name = s.scope_value)) )
                  AND NOT EXISTS (SELECT 1 FROM wms.stop_shipment_pallet_releases pr
                                  WHERE pr.stop_doc_id = s.id
                                    AND pr.pallet_id   = p.id
                                    AND pr.status      = N'released')
             THEN N'dat' ELSE N'RUNG' END AS [G4_khop_pham_vi],

        N'dat'                           AS [G5_da_tich],   -- đang duyệt chính sổ tích

        CASE WHEN NOT EXISTS (SELECT 1 FROM wms.fa_back_moves pk
                              WHERE pk.back_doc_id = @backDocId
                                AND pk.round       = @round
                                AND pk.kind        = N'pickup'
                                AND pk.pallet_id   = p.id)
             THEN N'dat' ELSE N'RUNG (FA da lay roi)' END AS [G6_chua_lay],

        CASE WHEN EXISTS (SELECT 1 FROM wms.fa_back_moves hv
                          WHERE hv.back_doc_id = @backDocId
                            AND hv.round       = @round
                            AND hv.kind        = N'handover'
                            AND hv.pallet_id   = p.id)
             THEN N'co' ELSE N'chua' END AS [da_ghi_giao],

        /* Kết luận: PDA có liệt con này không */
        CASE WHEN p.is_deleted = 0
              AND p.locator_id IS NOT NULL
              AND a.map_type = N'receiving'
              AND (   (s.scope_type = N'model'
                       AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                                   WHERE v.lot_id = p.id AND v.model = s.scope_value))
                   OR (s.scope_type = N'lot_name'
                       AND EXISTS (SELECT 1 FROM wms.boxes b
                                   WHERE b.lot_id = p.id AND b.is_deleted = 0
                                     AND b.lot_name = s.scope_value)) )
              AND NOT EXISTS (SELECT 1 FROM wms.stop_shipment_pallet_releases pr
                              WHERE pr.stop_doc_id = s.id AND pr.pallet_id = p.id
                                AND pr.status = N'released')
              AND NOT EXISTS (SELECT 1 FROM wms.fa_back_moves pk
                              WHERE pk.back_doc_id = @backDocId AND pk.round = @round
                                AND pk.kind = N'pickup' AND pk.pallet_id = p.id)
             THEN N'>>> PDA LIET'
             ELSE N'khong hien'
        END AS [KET_LUAN]
FROM    wms.fa_back_req_pallets rq
JOIN    wms.pallets  p ON p.id = rq.pallet_id
CROSS JOIN (SELECT scope_type, scope_value, id FROM wms.stop_shipments WHERE id = @stopId) s
LEFT JOIN map.locators        l ON l.id = p.locator_id
LEFT JOIN map.warehouse_areas a ON a.id = l.area_id
WHERE   rq.back_doc_id = @backDocId
  AND   rq.round_no    = @round
ORDER BY [KET_LUAN], [pallet_id];

/* ---- 4. Các map_type đang có, để đối chiếu cổng G3 ---------------------
   Nếu ô pallet đang đứng thuộc khu storage / vanning thì G3 rụng: SCS chưa
   đưa hàng ra khu nhận hàng, PDA chưa mời FA đến lấy là ĐÚNG THIẾT KẾ.      */
SELECT  N'4. CAC KHU TRONG HE THONG' AS [muc],
        a.map_type, a.area_code, COUNT(l.id) AS [so_o]
FROM    map.warehouse_areas a
LEFT JOIN map.locators l ON l.area_id = a.id AND l.is_deleted = 0
WHERE   a.is_deleted = 0
GROUP BY a.map_type, a.area_code
ORDER BY a.map_type, a.area_code;
