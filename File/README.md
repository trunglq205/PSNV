-- Preview trước
SELECT s.PartNo, s.VendorCode, s.MakerName AS MakerName_Cu, p.Vendor AS MakerName_Moi
FROM tblShortageSimulation s
INNER JOIN tbl_PartMater p ON s.PartNo = p.PartNo
WHERE s.VendorCode = p.Vendor
  AND (s.MakerName <> p.Vendor OR s.MakerName IS NULL)


  UPDATE s
SET s.MakerName = p.Vendor
FROM tblShortageSimulation s
INNER JOIN tbl_PartMater p ON s.PartNo = p.PartNo
WHERE s.VendorCode = p.Vendor
