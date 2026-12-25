/* ============================================================================
   SOI: LIST PALLET KHOÁ CÓ LỌT PALLET CHƯA CÓ VỊ TRÍ KHÔNG — CHỈ ĐỌC
   ----------------------------------------------------------------------------
   Câu SQL của danh sách phạm vi chỉ cho pallet KHÔNG có locator lọt vào khi nó
   có dòng `pickup` của chính phiếu đó (tức FA đã lấy hàng đi, và FaPickupAsync
   XOÁ locator có chủ ý). Màn hình thì đọc "đang ở FA" từ một nguồn khác — sổ
   wms.fa_back_moves khớp theo MÃ PALLET, trong khi SQL khớp theo pallet_id.

   Script này trả lời dứt điểm: lỗi nằm ở CÂU SQL (lọt pallet chưa từng gán vị
   trí) hay ở MÀN HÌNH (pallet ở FA nhưng hiện nhầm "Chưa gán vị trí").

   ĐỔI @DocNo thành số phiếu đang xem rồi chạy. Chỉ SELECT, không ghi gì.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @DocNo nvarchar(40) = N'STOP-20261224-002';   /* <<< ĐỔI Ở ĐÂY */

DECLARE @DocId bigint, @ScopeType nvarchar(20), @ScopeValue nvarchar(100);
SELECT  @DocId = s.id, @ScopeType = s.scope_type, @ScopeValue = s.scope_value
FROM    wms.stop_shipments s
WHERE   s.doc_no = @DocNo AND s.is_deleted = 0;

IF @DocId IS NULL
BEGIN
    PRINT N'Khong tim thay phieu ' + @DocNo;
    RETURN;
END

PRINT N'Phieu: ' + @DocNo + N'  (id=' + CAST(@DocId AS nvarchar(20))
      + N', ' + @ScopeType + N' = ' + @ScopeValue + N')';
PRINT N'';

/* Đúng những pallet mà danh sách phạm vi đang trả về, kèm LÝ DO lọt vào. */
SELECT   RTRIM(p.pallet_id)                      AS [PalletId],
         l.locator_code                          AS [LocatorHienTai],
         CASE WHEN p.locator_id IS NOT NULL      THEN N'co vi tri'
              WHEN pk.n > 0                      THEN N'khong vi tri — DA PICKUP (dung: o FA)'
              ELSE                                    N'khong vi tri — KHONG CO PICKUP (SAI: khong duoc lot)'
         END                                      AS [Vi_sao_lot_vao],
         ISNULL(pk.n, 0)                          AS [So_dong_pickup],
         pk.lot_no_trong_so                       AS [lot_no_ghi_trong_so],
         CASE WHEN pk.n > 0
               AND (pk.lot_no_trong_so IS NULL
                    OR pk.lot_no_trong_so <> RTRIM(p.pallet_id))
              THEN N'<<< LECH: man hinh khop theo ma nen se hien nham'
              ELSE N'' END                        AS [Canh_bao_man_hinh],
         ISNULL(p.si_no, N'')                     AS [si_no]
FROM     wms.pallets p
LEFT JOIN map.locators l ON l.id = p.locator_id
OUTER APPLY (
    SELECT COUNT(*) AS n,
           MAX(RTRIM(m.lot_no)) AS lot_no_trong_so
    FROM   wms.fa_back_moves m
    JOIN   wms.fa_back_docs  f ON f.id = m.back_doc_id
    WHERE  f.source_type = N'stop_shipment'
      AND  f.source_id   = @DocId
      AND  f.is_deleted  = 0
      AND  m.kind        = N'pickup'
      AND  m.pallet_id   = p.id
) pk
WHERE    p.is_deleted = 0
  AND    ISNULL(p.si_no, N'') <> N'CUSTOMER'
  AND    (p.locator_id IS NOT NULL OR pk.n > 0)
  AND    (   (@ScopeType = N'model'
              AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                          WHERE v.lot_id = p.id AND v.model = @ScopeValue))
          OR (@ScopeType = N'lot_name'
              AND EXISTS (SELECT 1 FROM wms.boxes b
                          WHERE b.lot_id = p.id AND b.is_deleted = 0
                            AND b.lot_name = @ScopeValue)) )
ORDER BY CASE WHEN p.locator_id IS NULL THEN 0 ELSE 1 END,
         p.pallet_id;

PRINT N'';
PRINT N'=== Doc cot [Vi_sao_lot_vao]: ===';
PRINT N'  - "DA PICKUP"  -> cau SQL dung, man hinh dang hien nham nhan.';
PRINT N'  - "KHONG CO PICKUP" -> cau SQL lot that, loi nam o SQL.';
PRINT N'=== Cot [Canh_bao_man_hinh] co dau <<< : so ghi lot_no lech voi ma   ===';
PRINT N'=== pallet, nen man hinh khop theo ma se truot du SQL khop dung id.  ===';
