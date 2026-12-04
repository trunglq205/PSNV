SELECT ID, mahang, vitri,
       '[' + Barcode + ']'        AS Barcode,
       LEN(Barcode)               AS LenBarcode,      -- chuỗi đúng dài 45
       ISNULL(TTcheck2, '<NULL>') AS TTcheck2,
       Dateinsert, Userid
FROM DM_FreeLocation WITH (NOLOCK)
WHERE Barcode LIKE '%572757;G0B322N00002%'
ORDER BY ID;

SELECT ReceivingCardID, '[' + Barcode + ']' AS Barcode, TemporaryAreaCode, CurrentQuantity, Status
FROM tblReceivingCard
WHERE ReceivingCardID = 572757;
