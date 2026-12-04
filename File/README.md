-- 1. Kế hoạch / đã nhận / còn lại của PO item (theo SP hệ thống)
EXEC GetPOPending @pono = '4500319632', @item = '0019';

-- 2. Các box đã quét nhận vào RC cho PO item này
SELECT rc.ReceivingCardID, rc.Status, d.ReceivingCardDetailID, d.Barcode,
       d.TotalQuantity, d.CurrentQuantity, d.DAInvoiceItemDetailID, d.IsPOPending,
       d.CreatedDate, d.CreatedBy
FROM tblReceivingCardDetail d
JOIN tblReceivingCard rc ON rc.ReceivingCardID = d.ReceivingCardID
WHERE d.Barcode LIKE '4500319632;0019;%'
   OR d.Barcode LIKE '4500319632;19;%'
ORDER BY d.CreatedDate;

-- 3. Tìm các bảng PO / DA có cột PONo, để tra chi tiết từng dòng kế hoạch
SELECT TABLE_NAME, COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE COLUMN_NAME IN ('PONo', 'PONumber', 'POItem')
ORDER BY TABLE_NAME;
