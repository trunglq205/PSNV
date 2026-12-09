-- RC 545810 bị trừ bao nhiêu lúc tạo card (09:05) và các thao tác chiều nay
SELECT Material, Plant, Sloc, StoreQuantity, Stock, ReasonOutStorage, ActionStatus, CreatedBy, CreatedDate
FROM tblStorageTicketDetail
WHERE Material = 'A2379-3G90'
  AND CreatedDate BETWEEN '2026-12-09 09:00' AND '2026-12-09 14:00'
ORDER BY CreatedDate;

-- Chi tiết box của RC 545810: box nào đã bị trừ
SELECT ReceivingCardDetailID, Barcode, TotalQuantity, CurrentQuantity, Status, UpdatedDate, UpdatedBy
FROM tblReceivingCardDetail
WHERE ReceivingCardID = 545810 AND UpdatedDate >= '2026-12-09'
ORDER BY UpdatedDate;
