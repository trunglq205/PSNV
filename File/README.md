;WITH Dup AS (
    SELECT InvoiceID, Plant, Sloc, Material
    FROM tblInvoiceDetail
    WHERE Status <> 1
    GROUP BY InvoiceID, Plant, Sloc, Material
    HAVING COUNT(*) > 1
)
SELECT inv.InvoiceNo, inv.VendorCode, inv.Status AS InvStatus,
       ind.InvoiceID, ind.InvoiceDetailID, ind.Material, ind.Plant, ind.Sloc,
       ind.DeliveryDate, ind.TotalQuantity, ind.Status AS DetailStatus,
       ind.CreatedDate, ind.CreatedBy,
       x.SoItem, x.SumPlan, x.SumActual, x.ItemStatus0,
       (SELECT COUNT(*) FROM tblReceivingCardDetail rcd
         JOIN tblInvoiceItemDetail i ON i.InvoiceItemDetailID = rcd.DAInvoiceItemDetailID
         WHERE i.InvoiceDetailID = ind.InvoiceDetailID) AS SoBoxDaNhan
FROM Dup
JOIN tblInvoiceDetail ind ON ind.InvoiceID = Dup.InvoiceID AND ind.Plant = Dup.Plant
                         AND ind.Sloc = Dup.Sloc AND ind.Material = Dup.Material AND ind.Status <> 1
JOIN tblInvoice inv ON inv.InvoiceID = ind.InvoiceID
OUTER APPLY (
    SELECT COUNT(*) AS SoItem, SUM(PlanQuantity) AS SumPlan, SUM(ActualQuantity) AS SumActual,
           SUM(CASE WHEN Status = 0 THEN 1 ELSE 0 END) AS ItemStatus0
    FROM tblInvoiceItemDetail i
    WHERE i.InvoiceDetailID = ind.InvoiceDetailID AND i.Status <> 1
) x
ORDER BY ind.InvoiceID, ind.Material, ind.DeliveryDate;
