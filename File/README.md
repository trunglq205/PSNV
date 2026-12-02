-- 1. SP / trigger / view nào ghi '9999999' vào tblReceivingCard
SELECT OBJECT_SCHEMA_NAME(object_id) AS SchemaName, OBJECT_NAME(object_id) AS ObjName
FROM sys.sql_modules
WHERE definition LIKE '%9999999%'
  AND definition LIKE '%tblReceivingCard%';

-- 2. SQL Agent job chạy lúc ~04:12 và mỗi giờ khoảng phút 27
SELECT j.name AS JobName, s.step_id, s.step_name, s.command,
       sch.freq_subday_interval, sch.active_start_time
FROM msdb.dbo.sysjobs j
JOIN msdb.dbo.sysjobsteps s ON s.job_id = j.job_id
LEFT JOIN msdb.dbo.sysjobschedules js ON js.job_id = j.job_id
LEFT JOIN msdb.dbo.sysschedules sch ON sch.schedule_id = js.schedule_id
WHERE j.enabled = 1
ORDER BY j.name, s.step_id;
