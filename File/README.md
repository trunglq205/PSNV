DECLARE @rc bigint = 99802, @from datetime = '2026-11-29';

-- 1. Lịch sử vị trí kho của RC (cất / lấy ra)
SELECT bl.*, b.Name AS Location
FROM tblBlockReceivingCard bl
LEFT JOIN tblBlock b ON b.BlockID = bl.BlockID
WHERE bl.ReceivingCardID = @rc
ORDER BY bl.ID;

-- 2. Lịch sử nhập/xuất của mã hàng (có người thao tác)
SELECT Material, Plant, Sloc, StoreQuantity, Stock, ReasonOutStorage, ActionStatus, CreatedBy, CreatedDate
FROM tblStorageTicketDetail
WHERE Material = 'PNPK3785001ZA/V1' AND CreatedDate >= @from
ORDER BY CreatedDate;

-- 3. Chi tiết box của RC
SELECT * FROM tblReceivingCardDetail WHERE ReceivingCardID = @rc;

-- 4. Lịch sử khu tạm / IQC theo barcode
SELECT ID, vitri, TTcheck2, Userid, Dateinsert, QCendtime, QCendtime2
FROM DM_FreeLocation
WHERE Barcode = '99802;PNPK3785001ZA/V1;3;1140;VR01;VE041;DECT';
