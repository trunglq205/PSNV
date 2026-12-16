UPDATE tblInvoiceItemDetail
SET PlanQuantity = ActualQuantity,
    Status       = 3,
    UpdatedDate  = GETDATE(),
    UpdatedBy    = '2015595',
    Noted        = 'FixINVNoBarcodePDA_20261216',
    DateNoted    = GETDATE()
WHERE PlanQuantity = 0 AND ActualQuantity > 0 AND Status = 0;
