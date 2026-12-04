SELECT rc.ReceivingCardID, d.Barcode, d.TotalQuantity, d.CreatedDate, d.CreatedBy
FROM tblReceivingCardDetail d
JOIN tblReceivingCard rc ON rc.ReceivingCardID = d.ReceivingCardID
WHERE d.Barcode LIKE '4500319632;0019;B0JCGD000002;%'
ORDER BY d.CreatedDate;
