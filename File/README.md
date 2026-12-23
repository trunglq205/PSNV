-- 1. Dòng kitting có LocationName/PicUser gán sẵn không
SELECT ID, Material, LocationName, PicUser, PickedQuantity, KittingStatus, UpdatedDate, UpdatedBy
FROM tblKittingListDetail
WHERE ID IN (3070950, 3071213);

-- 2. Trạng thái rack và Unit của 2 vị trí
SELECT b.Name, b.BlockID, b.Status AS BlockStatus, b.Unit,
       b.RackID, r.Status AS RackStatus, r.PIC
FROM tblBlock b
LEFT JOIN tblRack r ON r.RackID = b.RackID
WHERE b.Name IN ('2.P09G.1.09', '2.B09C.1.03');
