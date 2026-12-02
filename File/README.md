-- 1. Job IQC có cập nhật tblReceivingCard không (đáng nghi nhất trong các job)
EXEC sp_helptext 'Update_IQC_MCS_TEMP';

-- 2. Tìm câu lệnh UPDATE đã chạy (cần VIEW SERVER STATE)
SELECT TOP 20 qs.last_execution_time, qs.execution_count,
       OBJECT_NAME(st.objectid, st.dbid) AS ObjName,
       SUBSTRING(st.text, 1, 500) AS SqlText
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
WHERE st.text LIKE '%UPDATE%tblReceivingCard%'
  AND qs.last_execution_time >= '2026-12-02 08:20'
ORDER BY qs.last_execution_time DESC;
