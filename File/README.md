SELECT ID, KittingListID, Material, Quantity, QuantityReplace, PickedQuantity, KittingStatus, UpdatedDate, UpdatedBy
FROM tblKittingListDetail WHERE ID = 3025098;

SELECT KittingCardID, RCID, Quantity, Status, CreatedDate, CreatedBy
FROM tblKittingCard WHERE KittingListDetailId = 3025098 ORDER BY KittingCardID;

SELECT ReceivingCardID, TotalQuantity, CurrentQuantity, Status
FROM tblReceivingCard WHERE ReceivingCardID = 545810;
