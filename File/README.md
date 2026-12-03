-- Xem log các thao tác INSERT/UPDATE/DELETE gần đây trên bảng
SELECT 
    [Current LSN], Operation, Context, 
    [Transaction ID], [Begin Time], 
    AllocUnitName, [Transaction Name]
FROM fn_dblog(NULL, NULL)
WHERE AllocUnitName LIKE '%PartMater%'
ORDER BY [Current LSN] DESC
