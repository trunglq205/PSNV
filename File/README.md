/* ============================================================================
   PALLET TRONG DANH SÁCH PHẠM VI MÀ KHÔNG CÓ VỊ TRÍ — NÓ LÀ GÌ?
   ----------------------------------------------------------------------------
   CHỈ ĐỌC. Không có lệnh ghi nào, chạy được trên production.

   Từ 24/12 danh sách phạm vi lọc bằng  ISNULL(si_no,'') <> 'CUSTOMER'  chứ
   KHÔNG lọc theo locator, vì hai chuyện khác nhau cùng có locator rỗng:
     · hàng xuất cho khách  -> phải rớt khỏi danh sách
     · hàng ĐANG Ở BÊN FA   -> phải giữ  (FaPickupAsync cố ý xoá locator)

   Nên một pallet không có vị trí mà vẫn nằm trong danh sách thì rơi vào MỘT
   trong ba nhóm dưới đây. Cột [KetLuan] nói thẳng là nhóm nào.
   ========================================================================== */

SET NOCOUNT ON;

SELECT  s.doc_no                AS [Phieu],
        p.pallet_id             AS [PalletCode],
        p.id                    AS [PalletId],
        ISNULL(p.si_no, N'')    AS [SiNo],
        p.locator_id            AS [LocatorId],

        /* Có dòng FA đã lấy trong sổ đi lại của phiếu này không */
        CAST(CASE WHEN EXISTS (
                 SELECT 1
                 FROM   wms.fa_back_moves m
                 JOIN   wms.fa_back_docs  f ON f.id = m.back_doc_id
                 WHERE  f.source_type = N'stop_shipment'
                   AND  f.source_id   = s.id
                   AND  f.is_deleted  = 0
                   AND  m.kind        = N'pickup'
                   AND  m.pallet_id   = p.id)
             THEN 1 ELSE 0 END AS bit)                      AS [FaDaLay],

        /* Còn thùng trên pallet không — pallet rỗng là dấu hiệu hàng đã đi */
        ISNULL((SELECT SUM(v.qty) FROM wms.v_box_qty v
                WHERE v.lot_id = p.id), 0)                  AS [QtyConTren],

        CASE
            WHEN EXISTS (SELECT 1
                         FROM   wms.fa_back_moves m
                         JOIN   wms.fa_back_docs f ON f.id = m.back_doc_id
                         WHERE  f.source_type = N'stop_shipment'
                           AND  f.source_id   = s.id
                           AND  f.is_deleted  = 0
                           AND  m.kind        = N'pickup'
                           AND  m.pallet_id   = p.id)
                THEN N'1. DANG O BEN FA — dung, phai giu trong danh sach'

            WHEN ISNULL(p.si_no, N'') <> N''
                THEN N'2. CO si_no nhung khong phai CUSTOMER — dang phan bo cho mot SI, '
                   + N'hang co the da ra khoi vi tri de xep container'

            ELSE N'3. KHONG vi tri, KHONG si_no, KHONG co dau FA lay — '
               + N'can xem lai: co the job HD soft chua chay, hoac hang di bang loi khac'
        END                                                 AS [KetLuan]

FROM    wms.stop_shipments s
JOIN    wms.pallets p
        ON  p.is_deleted = 0
        AND p.locator_id IS NULL
        AND ISNULL(p.si_no, N'') <> N'CUSTOMER'
        AND (    (s.scope_type = N'model'
                  AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                              WHERE v.lot_id = p.id AND v.model = s.scope_value))
             OR  (s.scope_type = N'lot_name'
                  AND EXISTS (SELECT 1 FROM wms.boxes b
                              WHERE b.lot_id = p.id AND b.is_deleted = 0
                                AND b.lot_name = s.scope_value)) )
WHERE   s.is_deleted = 0
  AND   s.doc_status IN (N'active', N'pending_release')
ORDER BY s.doc_no, p.pallet_id;

PRINT N'';
PRINT N'=== Doc cot KetLuan. Nhom 1 la DUNG. Nhom 2 va 3 thi gui lai cho toi. ===';
