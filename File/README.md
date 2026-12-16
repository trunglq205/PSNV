SELECT OBJECT_NAME(object_id) AS ObjName,
       SUBSTRING(definition,
                 CHARINDEX('UPDATE tblInvoiceDetail', definition) ,
                 400) AS DoanCode
FROM sys.sql_modules
WHERE definition LIKE '%UPDATE tblInvoiceDetail%'
   OR definition LIKE '%UPDATE [[]dbo].[[]tblInvoiceDetail]%'
ORDER BY ObjName;
