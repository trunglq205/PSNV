-- Kiểm tra TypeModel_ID = 66 có trong bảng Model không
SELECT * FROM tbl_ModelMaster WHERE ID_ModelType = 66

-- Nếu có, kiểm tra tiếp CategoryID của nó có trong bảng Category không
SELECT m.ID_ModelType, m.Model_Name, m.CategoryID, c.CategogyID, c.CategogyName
FROM tbl_ModelMaster m
LEFT JOIN tbl_CategoryMaster c ON m.CategoryID = c.CategogyID
WHERE m.ID_ModelType = 66
