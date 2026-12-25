/* ============================================================================
   SOI MỘT PHIẾU DỪNG XUẤT: VÌ SAO PDA CÒN LIỆT, MÀ MÀN FA ĐỀ NGHỊ LẠI MẤT PHIẾU
   ----------------------------------------------------------------------------
   Hai màn hỏi hai câu khác nhau về cùng một phiếu:

   · Màn "FA back hàng" (web) hiện phiếu khi:
       doc_status IN ('active','pending_release')
       VÀ có ít nhất 1 pallet khớp luật, CÒN TRONG KHO SCS
          (is_deleted=0, locator_id IS NOT NULL, si_no <> 'CUSTOMER')

   · Danh sách "FA nhận hàng" (PDA) liệt pallet khi:
       doc_status IN ('active','pending_release')
       VÀ lượt hiện tại = 'scs_approved'
       VÀ pallet đang đứng trong khu NHẬN HÀNG
       VÀ khớp luật, chưa bị gỡ lẻ
       (TRƯỚC bản 25/12: KHÔNG xét si_no, KHÔNG xét pallet FA đã tích)

   Chênh nhau ở hai chỗ: si_no và sổ pallet FA đã tích. Script in ra cả hai để
   thấy đúng dòng nào rơi vào đâu.

   ĐỔI @DocNo rồi chạy. Chỉ SELECT, không ghi gì.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @DocNo nvarchar(40) = N'STOP-20261225-001';   /* <<< ĐỔI Ở ĐÂY */

DECLARE @DocId bigint, @ScopeType nvarchar(20), @ScopeValue nvarchar(100),
        @DocStatus nvarchar(30), @BackDocId bigint, @Round int, @RoundStatus nvarchar(30);

SELECT  @DocId = s.id, @ScopeType = s.scope_type,
        @ScopeValue = s.scope_value, @DocStatus = s.doc_status
FROM    wms.stop_shipments s
WHERE   s.doc_no = @DocNo AND s.is_deleted = 0;

IF @DocId IS NULL
BEGIN
    PRINT N'Khong tim thay phieu ' + @DocNo;
    RETURN;
END

SELECT  @BackDocId = f.id, @Round = f.current_round
FROM    wms.fa_back_docs f
WHERE   f.source_type = N'stop_shipment' AND f.source_id = @DocId AND f.is_deleted = 0;

SELECT  @RoundStatus = r.status
FROM    wms.fa_back_rounds r
WHERE   r.back_doc_id = @BackDocId AND r.round = @Round;

PRINT N'--- 1. Dau phieu ---';
PRINT N'  doc_no       : ' + @DocNo;
PRINT N'  doc_status   : ' + ISNULL(@DocStatus, N'(null)')
      + CASE WHEN @DocStatus IN (N'active', N'pending_release')
             THEN N'   [OK cho ca hai man]'
             ELSE N'   [<<< CA HAI MAN DEU AN PHIEU VI TRANG THAI NAY]' END;
PRINT N'  pham vi      : ' + @ScopeType + N' = ' + @ScopeValue;
PRINT N'  luot hien tai: ' + ISNULL(CAST(@Round AS nvarchar(10)), N'(chua co)')
      + N' / ' + ISNULL(@RoundStatus, N'(chua co)')
      + CASE WHEN ISNULL(@RoundStatus, N'') = N'scs_approved'
             THEN N'   [PDA duoc phep liet]'
             ELSE N'   [PDA KHONG liet — luot chua duoc SCS duyet]' END;
PRINT N'';

PRINT N'--- 2. Tung pallet khop luat: ai thay, ai khong ---';

SELECT   RTRIM(p.pallet_id)                  AS [PalletId],
         l.locator_code                      AS [Locator],
         a.map_type                          AS [Khu],
         ISNULL(p.si_no, N'')                AS [si_no],
         CASE WHEN ex.pallet_id IS NULL THEN N'' ELSE N'BO TICH luc tao' END   AS [Loai_tru],
         CASE WHEN rl.pallet_id IS NULL THEN N'' ELSE N'DA GO LE'      END      AS [Go_le],
         CASE WHEN rq.pallet_id IS NULL THEN N'khong' ELSE N'CO'       END      AS [FA_da_tich],
         CASE WHEN mv.pallet_id IS NULL THEN N'' ELSE N'DA LAY'        END      AS [Pickup],
         /* Man FA back hang (web) */
         CASE WHEN p.locator_id IS NOT NULL
               AND ISNULL(p.si_no, N'') <> N'CUSTOMER'
              THEN N'thay' ELSE N'KHONG' END  AS [Man_de_nghi_thay],
         /* Danh sach FA nhan hang (PDA), theo ban 25/12 */
         CASE WHEN p.locator_id IS NOT NULL
               AND a.map_type = N'receiving'
               AND rl.pallet_id IS NULL
               AND ex.pallet_id IS NULL
               AND (rq.pallet_id IS NOT NULL OR NOT EXISTS
                     (SELECT 1 FROM wms.fa_back_req_pallets z
                      WHERE z.back_doc_id = @BackDocId AND z.round_no = @Round))
              THEN N'liet' ELSE N'KHONG' END  AS [PDA_liet]
FROM     wms.pallets p
LEFT JOIN map.locators        l ON l.id = p.locator_id
LEFT JOIN map.warehouse_areas a ON a.id = l.area_id
LEFT JOIN wms.stop_shipment_pallet_excludes ex
       ON ex.stop_doc_id = @DocId AND ex.pallet_id = p.id
LEFT JOIN wms.stop_shipment_pallet_releases rl
       ON rl.stop_doc_id = @DocId AND rl.pallet_id = p.id AND rl.status = N'released'
LEFT JOIN wms.fa_back_req_pallets rq
       ON rq.back_doc_id = @BackDocId AND rq.round_no = @Round AND rq.pallet_id = p.id
OUTER APPLY (SELECT TOP 1 m.pallet_id
             FROM   wms.fa_back_moves m
             WHERE  m.back_doc_id = @BackDocId AND m.kind = N'pickup'
               AND  m.pallet_id = p.id) mv
WHERE    p.is_deleted = 0
  AND    (   (@ScopeType = N'model'
              AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                          WHERE v.lot_id = p.id AND v.model = @ScopeValue))
          OR (@ScopeType = N'lot_name'
              AND EXISTS (SELECT 1 FROM wms.boxes b
                          WHERE b.lot_id = p.id AND b.is_deleted = 0
                            AND b.lot_name = @ScopeValue)) )
ORDER BY p.pallet_id;

PRINT N'';
PRINT N'=== Doc ket qua ===';
PRINT N'  [FA_da_tich] = khong o TAT CA cac dong  -> FA chua tich con nao, hoac';
PRINT N'     luot do mo bang nut cu (khong ghi so). Khi do ban 25/12 KHONG siet,';
PRINT N'     nen PDA van liet ca phieu — dung nhu dang thay.';
PRINT N'  [Man_de_nghi_thay] = KHONG o moi dong    -> phieu bien khoi man de nghi.';
PRINT N'     Nhin cot si_no va Locator ngay ben canh de biet vi sao.';
