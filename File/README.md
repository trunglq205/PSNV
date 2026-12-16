-- 1. SP / trigger nào cập nhật TotalQuantity của tblInvoiceDetail
SELECT OBJECT_NAME(object_id) AS ObjName
FROM sys.sql_modules
WHERE definition LIKE '%tblInvoiceDetail%' AND definition LIKE '%TotalQuantity%';

-- 2. SP thêm item có ghi PlanQuantity = 0 như nhánh insert detail không
EXEC sp_helptext 'INVOICE_DETAIL_ITEM_Add';

-- 3. Hàng thực tế đã nhận vào invoice này
SELECT ReceivingCardID, Material, TotalQuantity, CurrentQuantity, Status, CreatedDate, CreatedBy
FROM tblReceivingCard WHERE DAInvId = 34584 ORDER BY CreatedDate;
