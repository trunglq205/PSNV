SELECT CAST(UpdatedDate AS date) AS Ngay, UpdatedBy, COUNT(*) AS SoItem
FROM tblInvoiceItemDetail
WHERE PlanQuantity = 0 AND ActualQuantity > 0 AND Status = 0
GROUP BY CAST(UpdatedDate AS date), UpdatedBy
ORDER BY Ngay;
