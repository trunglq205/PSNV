-- 1. Các RC đang tồn của mã: ngày nhận, ngày cất, vị trí, nguồn gốc
SELECT rc.ReceivingCardID, b.Name AS Location, rc.Plant, rc.Sloc,
       rc.ReceivingCardDate, rc.ReceivingCardTime, rc.CreatedDate AS RCCreated,
       bl.CreatedDate AS StoreDate, rc.CurrentQuantity, rc.Status,
       rc.TemporaryAreaCode, rc.Reason
FROM tblReceivingCard rc
JOIN tblBlockReceivingCard bl ON bl.ReceivingCardID = rc.ReceivingCardID AND bl.Status = 0
JOIN tblBlock b ON b.BlockID = bl.BlockID
WHERE rc.Material = 'PNYM1113ZB/AS' AND rc.Status = 0 AND rc.CurrentQuantity > 0
ORDER BY rc.ReceivingCardDate, rc.ReceivingCardTime;

-- 2. Các dòng kitting FA của mã còn chưa đủ (để xem dòng nào "chiếm" hàng 15/12 trước)
SELECT d.ID, k.Deliverydate, d.Plant, d.Sloc, d.Quantity, d.QuantityReplace,
       d.PickedQuantity, d.KittingStatus, d.KittingTimeType
FROM tblKittingListDetail d
JOIN tblKittingList k ON k.ID = d.KittingListID
WHERE d.Material = 'PNYM1113ZB/AS'
  AND k.KittingType = 0
  AND d.KittingStatus = 0
  AND k.Deliverydate <= '2026-12-24'
ORDER BY k.Deliverydate, d.ID;
