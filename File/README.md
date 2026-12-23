-- 1. Tồn theo vị trí mà backend dùng: 2.P09G.1.09 có trong đây không
CREATE TABLE #loc (Name nvarchar(100), Plant nvarchar(10), Sloc nvarchar(10),
                   Material nvarchar(50), CurrentQuantity float);
INSERT INTO #loc EXEC GetLocationAndQtyMateral;
SELECT * FROM #loc WHERE Material = 'PNYM1113ZB/AS';
DROP TABLE #loc;

-- 2. Nội dung 2 SP
EXEC sp_helptext 'GetLocationAndQtyMateral';
EXEC sp_helptext 'GetKittingListDetailsNew';
