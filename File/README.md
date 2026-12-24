DECLARE @no NVARCHAR(50) = '2600000631', @mat NVARCHAR(50) = 'LPP1240X990A',
        @po NVARCHAR(50) = '4500325526', @gc NVARCHAR(50) = '21037165';

-- 1. Số này là DA hay Invoice?
SELECT 'DA' AS Src, DAID AS ID, DANo AS No, VendorCode, STATUS, CreatedDate,
       DATEDIFF(DAY, CreatedDate, GETDATE()) AS DaysOld
FROM tblDA WHERE DANo LIKE '%' + @no + '%'
UNION ALL
SELECT 'INV', InvoiceID, InvoiceNo, VendorCode, STATUS, CreatedDate,
       DATEDIFF(DAY, CreatedDate, GETDATE())
FROM tblInvoice WHERE InvoiceNo LIKE '%' + @no + '%';

-- 2. Chi tiết DA: đối chiếu từng điều kiện
SELECT da.DANo, da.STATUS AS DaStatus, DATEDIFF(DAY, da.CreatedDate, GETDATE()) AS DaysOld,
       dad.DADetailID, dad.Material, dad.Sloc, dad.STATUS AS DetailStatus,
       did.DAItemDetailID, did.DAItem, did.PONo, did.POItem, did.PlanQuantity, did.STATUS AS ItemStatus,
       CASE WHEN EXISTS (SELECT 1 FROM tblMasterSloc m WHERE m.Sloc = dad.Sloc AND m.Address = 'JPT') THEN 1 ELSE 0 END AS IsJPT,
       CASE WHEN dad.Sloc IN (SELECT Sloc FROM tblTypeFrequency WHERE Category = 'NG') THEN 1 ELSE 0 END AS IsNGSloc,
       v.GlobalCode, v.STATUS AS VendorStatus
FROM tblDA da
JOIN tblDADetail dad ON dad.DAID = da.DAID
LEFT JOIN tblDAItemDetail did ON did.DADetailID = dad.DADetailID
LEFT JOIN tblVendor v ON v.VendorCode = da.VendorCode
WHERE da.DANo LIKE '%' + @no + '%'
ORDER BY dad.Material, did.DAItem;

-- 3. Item theo PO/Material (nếu là Invoice)
SELECT inv.InvoiceNo, inv.STATUS, ind.InvoiceDetailID, ind.Material, ind.Sloc, ind.STATUS AS DetailStatus,
       iid.InvoiceItemDetailID, iid.InvoiceItem, iid.PONo, iid.POItem, iid.PlanQuantity, iid.ActualQuantity, iid.STATUS AS ItemStatus
FROM tblInvoice inv
JOIN tblInvoiceDetail ind ON ind.InvoiceID = inv.InvoiceID
JOIN tblInvoiceItemDetail iid ON iid.InvoiceDetailID = ind.InvoiceDetailID
WHERE inv.InvoiceNo LIKE '%' + @no + '%';
