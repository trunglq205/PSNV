EXEC sp_helptext 'CreateReceivingCard';
EXEC sp_helptext 'UpdateQuantityForReveivingCardNew';

-- Trigger trên tblReceivingCard
SELECT name, OBJECT_DEFINITION(object_id) AS Def
FROM sys.triggers WHERE parent_id = OBJECT_ID('tblReceivingCard');

-- Default constraint của cột UpdatedBy
SELECT dc.name, dc.definition
FROM sys.default_constraints dc
JOIN sys.columns c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
WHERE dc.parent_object_id = OBJECT_ID('tblReceivingCard') AND c.name = 'UpdatedBy';
