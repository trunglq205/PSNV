SELECT LotNo, Model, Product_Date, Line, Quantity, Create_Date 
FROM tblPartCard_ROM 
WHERE LotNo LIKE '2701%'
ORDER BY Create_Date DESC
