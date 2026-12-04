-- Các dòng DA / invoice của PO item này, và dòng nào đã có RC
SELECT 'DA' AS Nguon, d.*
FROM tblDAItemDetail d
WHERE d.PONo = '4500319632' AND d.POItem IN ('0019', '00019', '19');

SELECT 'Invoice' AS Nguon, i.*
FROM tblInvoiceItemDetail i
WHERE i.PONo = '4500319632' AND i.POItem IN ('0019', '00019', '19');
