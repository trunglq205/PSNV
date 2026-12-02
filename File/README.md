last_execution_time     execution_count      last_rows            ObjName                                                                                                                          Statement
----------------------- -------------------- -------------------- -------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
2026-12-02 08:27:20.150 250                  22489                QM_Update_Auto                                                                                                                   UPDATE q
SET 
   -- q.SamplingCheck = j.SamplingCheck,
   -- q.RohsCheck = j.RohsCheck,
    q.PL = j.IQCPL,
    --q.Rohs = j.Rohs,
    q.UpdatedDate = GETDATE(),
    q.UpdatedBy = @UserId
FROM dbo.tblReceivingCard q
INNER JOIN OPENJSON(@JsonUpdate
2026-12-02 08:27:20.070 25424                1643                 QM_Update_Auto                                                                                                                   INSERT INTO @Data (VendorCode,Plant , Material,SamplingCheck,RohsCheck,IQCPL,Rohs)
        SELECT
        jsonValues.VendorCode,
        jsonValues.Plant,
        jsonValues.Material,
        jsonValues.SamplingCheck,
        jsonValues.RohsCheck,
	
2026-12-02 08:27:20.080 18120                1643                 QM_Update_Auto                                                                                                                   UPDATE m
		 SET
           m.SamplingCheck= d.SamplingCheck,
           m.RohsCheck= d.RohsCheck,
		   m.IQCPL= d.IQCPL,
		   m.Rohs = d.Rohs,
           m.UpdatedDate = GETDATE(),
           m.UpdatedBy = @UserId
         FROM [dbo].[tblQM] m
   

(3 rows affected)


Completion time: 2026-12-02T09:01:36.9176457+07:00
