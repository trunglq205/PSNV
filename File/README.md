/* ===========================================================================
   VÌ SAO CHUYỂN PALLET RA KHU NHẬN HÀNG MÀ KHÔNG GHI "ĐÃ GIAO FA"

   Cổng ReturnBackMoveGate.CheckDeliverableAsync có HAI lối ra khác nhau:

     · Tìm thấy phiếu nhưng chưa scs_approved  -> NÉM LỖI, người quét thấy ngay
     · Không tìm thấy phiếu nào                -> TRẢ NULL, IM LẶNG, lượt
                                                  chuyển vẫn thành công

   Chuyển được mà không báo lỗi gì = rơi vào lối thứ hai. Script này soi từng
   điều kiện để biết đứt ở đâu.

   CHỈ ĐỌC. Chạy được trên cả CSDL không phải _DEV.
   =========================================================================== */

SET NOCOUNT ON;

DECLARE @PalletId char(12) = N'';   /* <-- DIEN MA PALLET 12 SO VAO DAY */

IF @PalletId = N''
BEGIN
    PRINT N'Hay dien @PalletId o dong tren roi chay lai.';
    RETURN;
END

DECLARE @Id bigint = (SELECT TOP 1 p.id FROM wms.pallets p
                      WHERE RTRIM(p.pallet_id) = RTRIM(@PalletId) AND p.is_deleted = 0);

IF @Id IS NULL
BEGIN
    PRINT N'Khong tim thay pallet ' + @PalletId + N' (hoac da bi xoa).';
    RETURN;
END

PRINT N'=== Pallet ' + @PalletId + N' (id=' + CAST(@Id AS nvarchar(20)) + N') ===';
PRINT N'';

/* --- 1. Pallet đang ở đâu, mang dấu gì ----------------------------------
   Cổng chỉ chạy khi chuyển TỪ khu lưu kho SANG khu nhận hàng. Nếu map_type
   hiện tại không phải 'receiving' thì lượt chuyển chưa tới đích.             */
SELECT  p.pallet_id, p.disposition, p.inspection_status, p.stop_shipment,
        lo.locator_code, ar.area_code, ar.map_type AS [Khu hien tai]
FROM    wms.pallets p
LEFT JOIN map.locators        lo ON lo.id = p.locator_id
LEFT JOIN map.warehouse_areas ar ON ar.id = lo.area_id
WHERE   p.id = @Id;

/* --- 2. ĐIỀU KIỆN QUYẾT ĐỊNH: serial 'received' tro vao pallet nay ------
   Đây chính là câu FindDeliverableByPalletAsync dùng. RỖNG = cổng trả null và
   im lặng, đúng triệu chứng "chuyển xong khong thay gi".                     */
PRINT N'';
PRINT N'--- 2. Serial dang cho giao (status = received) tren pallet nay ---';

SELECT  d.doc_no, r.status AS [Trang thai luong back], COUNT(*) AS [So serial]
FROM    wms.return_instruction_serials s
JOIN    wms.return_instructions d ON d.id = s.doc_id AND d.is_deleted = 0
LEFT JOIN wms.fa_back_docs   f ON f.source_type = N'return_instruction'
                              AND f.source_id = d.id AND f.is_deleted = 0
LEFT JOIN wms.fa_back_rounds r ON r.back_doc_id = f.id AND r.round = f.current_round
WHERE   s.pallet_id  = @Id
  AND   s.status     = N'received'
  AND   s.is_deleted = 0
GROUP BY d.doc_no, r.status;

/* --- 3. Neu muc 2 RONG: pallet nay co serial nao khong, trang thai gi? ---
   Phan biet ba kha nang:
     · khong dong nao       -> serial chua tro vao pallet (muc 2a chua lam,
                               hoac tro vao pallet KHAC)
     · co nhung 'at_fa'     -> da giao roi, khong phai chua giao
     · co nhung 'returned'  -> FA da tra ve roi                               */
PRINT N'';
PRINT N'--- 3. TAT CA serial tro vao pallet nay, theo trang thai ---';

SELECT  d.doc_no, s.status, COUNT(*) AS [So serial],
        MIN(s.serial_no) AS [Serial dau]
FROM    wms.return_instruction_serials s
JOIN    wms.return_instructions d ON d.id = s.doc_id
WHERE   s.pallet_id = @Id AND s.is_deleted = 0
GROUP BY d.doc_no, s.status
ORDER BY d.doc_no, s.status;

/* --- 4. Luong back cua cac phieu lien quan -------------------------------
   Phai la 'scs_approved' thi cong moi cho giao. Khac the -> cong NEM LOI
   (nguoi quet se thay), khong phai im lang.                                  */
PRINT N'';
PRINT N'--- 4. Luong back cua phieu lien quan toi pallet nay ---';

SELECT DISTINCT
        d.doc_no, d.doc_status,
        f.id AS [back_doc_id], f.current_round,
        r.status AS [Trang thai lan],
        r.requested_at, r.fa_approved_at, r.scs_approved_at
FROM    wms.return_instruction_serials s
JOIN    wms.return_instructions d ON d.id = s.doc_id
LEFT JOIN wms.fa_back_docs   f ON f.source_type = N'return_instruction'
                              AND f.source_id = d.id AND f.is_deleted = 0
LEFT JOIN wms.fa_back_rounds r ON r.back_doc_id = f.id AND r.round = f.current_round
WHERE   s.pallet_id = @Id AND s.is_deleted = 0;

/* --- 5. So giao nhan da ghi gi cho pallet nay ---------------------------- */
PRINT N'';
PRINT N'--- 5. Nhat ky giao nhan cua pallet nay ---';

SELECT  m.kind, m.round, m.model, m.qty, m.locator_code, m.moved_at, m.moved_by
FROM    wms.fa_back_moves m
WHERE   m.pallet_id = @Id
ORDER BY m.moved_at, m.id;

/* --- 6. Lich su chuyen vi tri -------------------------------------------
   Xac nhan luot chuyen vua roi la TU khu luu kho SANG khu nhan hang, va do
   NGUOI that bam (cong bo qua luot do job dong bo HD soft day ve).           */
PRINT N'';
PRINT N'--- 6. 10 su kien kho gan nhat cua pallet nay ---';

SELECT TOP 10
        e.event_at, e.event_code, e.actor, e.note
FROM    wms.stock_events e
WHERE   e.pallet_id = @Id
ORDER BY e.event_at DESC, e.id DESC;

PRINT N'';
PRINT N'=== Het ===';
