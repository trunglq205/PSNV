BEGIN TRAN;

UPDATE tblInvoiceItemDetail
SET Status      = 3,
    UpdatedDate = GETDATE(),
    UpdatedBy   = '2015595',
    Noted       = 'CloseNGPending_20261216',
    DateNoted   = GETDATE()
WHERE InvoiceItemDetailID IN (271450, 348763)
  AND Status = 0;

-- Phải báo đúng 2 row affected

-- Kiểm tra màn Select List NG không còn 2 phiếu này
SELECT iid.InvoiceItemDetailID, iid.PlanQuantity, iid.ActualQuantity, iid.Status
FROM tblInvoiceItemDetail iid
WHERE iid.InvoiceItemDetailID IN (271450, 348763);

-- COMMIT;   hoặc   ROLLBACK;
