BEGIN TRAN;

UPDATE tblInvoiceItemDetail
SET PlanQuantity = ActualQuantity,
    Status       = <STATUS_DONG>,
    UpdatedDate  = GETDATE(),
    UpdatedBy    = '<mã user của bạn>',
    Noted        = 'FixPlan0_20261216',
    DateNoted    = GETDATE()
WHERE PlanQuantity = 0 AND ActualQuantity > 0 AND Status = 0;
-- Dự kiến 63 dòng
