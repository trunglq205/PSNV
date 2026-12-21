SELECT p.detail_level                                   AS [Muc khai],
       COUNT(DISTINCT p.id)                             AS [So pallet],
       SUM(CASE WHEN bl.serial_no IS NOT NULL THEN 1 ELSE 0 END) AS [So dong CO serial],
       SUM(CASE WHEN bl.serial_no IS NULL     THEN 1 ELSE 0 END) AS [So dong KHONG serial]
FROM        wms.pallets p
LEFT JOIN   wms.boxes      b  ON b.lot_id = p.id  AND b.is_deleted  = 0
LEFT JOIN   wms.box_lines  bl ON bl.box_id = b.id AND bl.is_deleted = 0
WHERE  p.is_deleted = 0 AND p.stop_shipment = 1
GROUP BY p.detail_level;
