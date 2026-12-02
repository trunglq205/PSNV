SELECT cc.name, cc.definition
FROM   sys.check_constraints cc
JOIN   sys.objects o ON o.object_id = cc.parent_object_id
JOIN   sys.schemas s ON s.schema_id = o.schema_id
WHERE  s.name = N'wms' AND o.name = N'inventory_counts';
