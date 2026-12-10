SELECT DISTINCT inv.InvoiceID, inv.InvoiceNo, inv.LotNo, inv.VendorCode, inv.STATUS,
       inv.CreatedDate, inv.CreatedBy, ind.Material, ind.Sloc, ind.TotalQuantity,
       iid.PONo, iid.POItem, iid.PlanQuantity, iid.ActualQuantity, iid.STATUS AS ItemStatus
FROM tblInvoice inv
JOIN tblInvoiceDetail ind     ON ind.InvoiceID = inv.InvoiceID AND ind.STATUS <> 1
JOIN tblInvoiceItemDetail iid ON iid.InvoiceDetailID = ind.InvoiceDetailID AND iid.STATUS = 0
JOIN tblVendor vd             ON vd.VendorCode = inv.VendorCode AND vd.STATUS <> 1
WHERE inv.InvoiceNo LIKE '%PMD Recycle%'
  AND inv.STATUS = 0
  AND NOT EXISTS (SELECT 1 FROM tblMasterSloc m WHERE m.Sloc = ind.Sloc AND m.Address = 'JPT')
ORDER BY inv.CreatedDate DESC;
