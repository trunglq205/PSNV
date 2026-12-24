-- NCC nào có GlobalCode 21037165
SELECT VendorCode, GlobalCode, STATUS FROM tblVendor WHERE GlobalCode LIKE '%21037165%';

-- PO/Material này có ở DA hay Invoice nào không (bất kể số chứng từ)
SELECT 'DA' AS Src, da.DANo, da.VendorCode, da.CreatedDate, dad.Material, did.DAItem, did.PONo, did.POItem, did.PlanQuantity, did.STATUS
FROM tblDA da
JOIN tblDADetail dad ON dad.DAID = da.DAID
JOIN tblDAItemDetail did ON did.DADetailID = dad.DADetailID
WHERE did.PONo = '4500325526' OR dad.Material = 'LPP1240X990A'
UNION ALL
SELECT 'INV', inv.InvoiceNo, inv.VendorCode, inv.CreatedDate, ind.Material, iid.InvoiceItem, iid.PONo, iid.POItem, iid.PlanQuantity, iid.STATUS
FROM tblInvoice inv
JOIN tblInvoiceDetail ind ON ind.InvoiceID = inv.InvoiceID
JOIN tblInvoiceItemDetail iid ON iid.InvoiceDetailID = ind.InvoiceDetailID
WHERE iid.PONo = '4500325526' OR ind.Material = 'LPP1240X990A'
ORDER BY 4 DESC;
