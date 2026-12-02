DECLARE @t1 datetime = '2026-12-02 08:26:00', @t2 datetime = '2026-12-02 08:29:00';

-- Các bảng có cột UpdatedDate/CreatedDate được ghi đúng khoảng giờ đó
SELECT 'tblStorageTicketDetail' AS Bang, Material, Sloc, StoreQuantity, ReasonOutStorage, CreatedBy, CreatedDate
FROM tblStorageTicketDetail
WHERE Material = 'PNPK3785001ZA/V1' AND CreatedDate BETWEEN @t1 AND @t2;

SELECT 'tblBlockReceivingCard' AS Bang, *
FROM tblBlockReceivingCard
WHERE ReceivingCardID = 99802 AND (CreatedDate BETWEEN @t1 AND @t2 OR UpdatedDate BETWEEN @t1 AND @t2);

-- Các RC khác cũng bị 9999999 cập nhật sáng nay: cùng một đợt hay chỉ một RC
SELECT ReceivingCardID, Material, Status, TemporaryAreaCode, CurrentQuantity, UpdatedDate
FROM tblReceivingCard
WHERE UpdatedBy = '9999999' AND UpdatedDate >= '2026-12-02'
ORDER BY UpdatedDate;
