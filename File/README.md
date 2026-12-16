SELECT inv.InvoiceID, inv.InvoiceNo, inv.VendorCode, inv.CreatedDate,
       ind.InvoiceDetailID, ind.Material, iid.InvoiceItemDetailID,
       iid.PlanQuantity, iid.ActualQuantity, iid.Noted, iid.UpdatedDate,
       CASE
         WHEN iid.PlanQuantity = 0 AND iid.ActualQuantity > 0       THEN '1/2. Plan=0 nhưng đã nhận'
         WHEN iid.ActualQuantity > iid.PlanQuantity                 THEN '1. Nhận dư'
         WHEN iid.ActualQuantity = iid.PlanQuantity AND iid.PlanQuantity > 0 THEN '2/4. Đủ nhưng Status bị đặt lại 0'
         WHEN iid.ActualQuantity = 0 AND EXISTS (
              SELECT 1 FROM tblInvoiceDetail d2
              WHERE d2.InvoiceID = ind.InvoiceID AND d2.Material = ind.Material
                AND d2.InvoiceDetailID <> ind.InvoiceDetailID AND d2.Status <> 1) THEN '3. Detail trùng'
         WHEN iid.ActualQuantity > 0                                THEN '1. Nhận thiếu'
         ELSE 'Chưa nhận gì'
       END AS NguyenNhan
FROM tblInvoice inv
JOIN tblInvoiceDetail ind     ON ind.InvoiceID = inv.InvoiceID AND ind.STATUS <> 1
JOIN tblInvoiceItemDetail iid ON iid.InvoiceDetailID = ind.InvoiceDetailID AND iid.STATUS = 0
WHERE inv.STATUS = 0
  AND inv.InvoiceNo NOT LIKE '%PMD%'
  AND inv.CreatedDate < DATEADD(MONTH, -2, GETDATE())
ORDER BY inv.CreatedDate;
