-- Xem lịch sử restore database
SELECT 
    rs.destination_database_name AS DatabaseName,
    rs.restore_date AS RestoreDate,
    rs.user_name AS RestoredBy,
    bs.backup_finish_date AS BackupDate,
    bs.server_name AS BackupServer,
    bmf.physical_device_name AS BackupFile
FROM msdb.dbo.restorehistory rs
INNER JOIN msdb.dbo.backupset bs ON rs.backup_set_id = bs.backup_set_id
INNER JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE rs.destination_database_name = DB_NAME()
ORDER BY rs.restore_date DESC
