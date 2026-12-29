/* ============================================================================
   DON NHUNG DONG kind='return' GHI NHAM
   ----------------------------------------------------------------------------
   NGUYEN NHAN: PalletService.MoveToLocatorAsync goi FaReturnGate
   .ApplyToPalletAsync cho MOI luot vao khu Nhan hang, ke ca luot SCS keo hang tu
   kho ra. Ham do ghi dong kind='return' = "FA da giao pallet nay nguoc sang SCS".
   Hau qua: danh sach "FA giao lai" hien pallet ma FA CHUA HE giao.
   Ban sua 28/12 (gac theo faGiaoHang) chan khong cho sinh them, NHUNG khong tu
   xoa nhung dong da ghi — day la viec cua script nay.

   @WhatIf = 1 (mac dinh): chi LIET KE, khong xoa gi.
============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'TU CHOI: script nay GHI, chi chay tren database _DEV. DB hien tai = %s', 16, 1, DB_NAME());
    SET NOEXEC ON;
END;
GO

DECLARE @WhatIf     bit           = 1;
DECLARE @sourceType NVARCHAR(30)  = N'stop_shipment';
DECLARE @docNo      NVARCHAR(50)  = N'STOP-20261225-002';

DECLARE @sourceId BIGINT, @backDocId BIGINT;

IF @sourceType = N'stop_shipment'
    SELECT @sourceId = id FROM wms.stop_shipments     WHERE doc_no = @docNo AND is_deleted = 0;
ELSE
    SELECT @sourceId = id FROM wms.return_instructions WHERE doc_no = @docNo AND is_deleted = 0;

SELECT @backDocId = id FROM wms.fa_back_docs
WHERE  source_type = @sourceType AND source_id = @sourceId AND is_deleted = 0;

/* ---- 1. TOAN BO NHAT KY GIAO NHAN CUA PHIEU ---------------------------
   Doc theo thoi gian de thay ro: dong 'return' ghi nham thuong dung NGAY SAU
   dong 'handover' cua cung pallet (cung mot luot SCS quet vao o khu Nhan hang),
   trong khi mot dong 'return' THAT phai den SAU 'pickup'.                    */
SELECT  N'1. NHAT KY' AS [muc],
        m.id, m.round, m.kind,
        RTRIM(p.pallet_id) AS [pallet_id],
        m.locator_code, m.moved_at, m.moved_by,
        CASE WHEN m.kind <> N'return' THEN N''
             WHEN EXISTS (SELECT 1 FROM wms.fa_back_moves pk
                          WHERE pk.back_doc_id = m.back_doc_id
                            AND pk.pallet_id   = m.pallet_id
                            AND pk.kind        = N'pickup'
                            AND pk.moved_at    < m.moved_at)
             THEN N'hop le (co pickup truoc do)'
             ELSE N'>>> NGHI GHI NHAM (khong co pickup nao truoc do)'
        END AS [danh_gia]
FROM    wms.fa_back_moves m
JOIN    wms.pallets p ON p.id = m.pallet_id
WHERE   m.back_doc_id = @backDocId
ORDER BY m.moved_at, m.id;

/* ---- 2. NHUNG DONG SE BI XOA ------------------------------------------
   Tieu chi: kind='return' MA pallet do chua he co dong 'pickup' nao TRUOC thoi
   diem ghi. FA chua lay hang thi khong the da giao tra.                       */
SELECT  N'2. SE XOA' AS [muc],
        m.id, m.round, RTRIM(p.pallet_id) AS [pallet_id], m.moved_at, m.moved_by
FROM    wms.fa_back_moves m
JOIN    wms.pallets p ON p.id = m.pallet_id
WHERE   m.back_doc_id = @backDocId
  AND   m.kind = N'return'
  AND   NOT EXISTS (SELECT 1 FROM wms.fa_back_moves pk
                    WHERE pk.back_doc_id = m.back_doc_id
                      AND pk.pallet_id   = m.pallet_id
                      AND pk.kind        = N'pickup'
                      AND pk.moved_at    < m.moved_at)
ORDER BY m.moved_at;

IF @WhatIf = 1
BEGIN
    PRINT N'=== CHE DO XEM TRUOC (@WhatIf = 1) — khong xoa gi ===';
    PRINT N'Doc ky phan 2 roi dat @WhatIf = 0 de xoa that.';
    RETURN;
END;

BEGIN TRY
    BEGIN TRAN;

    /* KHONG dung toi wms.fa_back_move_serials.
       Bang do khoa theo (back_doc_id, round, pallet_id) va KHONG co cot kind,
       nen khong the biet ban chup nao thuoc dong 'return' ghi nham va ban chup
       nao thuoc luot 'handover' hop le cua cung pallet trong cung luot. Xoa theo
       khoa do la xoa nham ca ban chup dung. Ban chup serial luc giao van con gia
       tri du dong 'return' bi go, nen de nguyen la lua chon dung. */

    DELETE m
    FROM   wms.fa_back_moves m
    WHERE  m.back_doc_id = @backDocId
      AND  m.kind = N'return'
      AND  NOT EXISTS (SELECT 1 FROM wms.fa_back_moves pk
                       WHERE pk.back_doc_id = m.back_doc_id
                         AND pk.pallet_id   = m.pallet_id
                         AND pk.kind        = N'pickup'
                         AND pk.moved_at    < m.moved_at);
    PRINT N'   - Da xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong return ghi nham.';

    COMMIT;
    PRINT N'=== XONG ===';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO

SET NOEXEC OFF;
GO
