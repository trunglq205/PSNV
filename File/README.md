SELECT distinct SI FROM (SELECT SUBSTRING(SINo,0,3) as SI FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside]) a
