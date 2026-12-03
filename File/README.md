-- Preview trước
SELECT s.PartNo, s.VendorCode, s.MakerName AS MakerName_Cu, p.MakerName AS MakerName_Moi
FROM tblShortageSimulation s
INNER JOIN tbl_PartMater p ON s.PartNo = p.PartNo AND s.VendorCode = p.VendorCode
WHERE s.MakerName <> p.MakerName OR s.MakerName IS NULL

-- Nếu đúng thì chạy update
UPDATE s
SET s.MakerName = p.MakerName
FROM tblShortageSimulation s
INNER JOIN tbl_PartMater p ON s.PartNo = p.PartNo AND s.VendorCode = p.VendorCode
