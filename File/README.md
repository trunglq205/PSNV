SELECT qs.last_execution_time, qs.execution_count, qs.last_rows,
       OBJECT_NAME(st.objectid, st.dbid) AS ObjName,
       SUBSTRING(st.text, qs.statement_start_offset / 2 + 1,
                 (CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(st.text)
                       ELSE qs.statement_end_offset END - qs.statement_start_offset) / 2 + 1) AS Statement
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
WHERE qs.last_execution_time BETWEEN '2026-12-02 08:27:15' AND '2026-12-02 08:27:30'
  AND st.text LIKE '%tblReceivingCard%'
  AND st.text LIKE '%UpdatedBy%'
ORDER BY qs.last_rows DESC;
