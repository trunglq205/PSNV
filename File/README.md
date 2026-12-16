SELECT DISTINCT inv.InvoiceID, inv.InvoiceNo, inv.VendorCode, inv.CreatedDate,
       ind.InvoiceDetailID, ind.Material, ind.Sloc, ind.TotalQuantity,
       iid.InvoiceItemDetailID, iid.PlanQuantity, iid.ActualQuantity, iid.Status,
       iid.Noted, iid.UpdatedDate, iid.UpdatedBy,
       (SELECT COUNT(*) FROM tblReceivingCardDetail rcd
         WHERE rcd.DAInvoiceItemDetailID = iid.InvoiceItemDetailID) AS SoBoxDaNhan
FROM tblInvoice inv
JOIN tblInvoiceDetail ind     ON ind.InvoiceID = inv.InvoiceID AND ind.STATUS <> 1
JOIN tblInvoiceItemDetail iid ON iid.InvoiceDetailID = ind.InvoiceDetailID AND iid.STATUS = 0
JOIN tblVendor vd             ON vd.VendorCode = inv.VendorCode AND vd.STATUS <> 1
WHERE inv.STATUS = 0
  AND ind.Sloc IN (SELECT Sloc FROM tblTypeFrequency WHERE Category = 'NG')
  AND NOT EXISTS (SELECT 1 FROM tblMasterSloc m WHERE m.Sloc = ind.Sloc AND m.Address = 'JPT')
ORDER BY inv.CreatedDate;
