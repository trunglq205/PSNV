SELECT TOP 50
    te.name AS EventName,
    t.LoginName, t.DatabaseName, t.ObjectName,
    t.StartTime, t.TextData
FROM sys.fn_trace_gettable(
    (SELECT path FROM sys.traces WHERE id = 1), DEFAULT) t
JOIN sys.trace_events te ON t.EventClass = te.trace_event_id
WHERE t.DatabaseName = DB_NAME()
  AND t.ObjectName LIKE '%PartMater%'
ORDER BY t.StartTime DESC
