  
  
--select MONTH( DATEADD(month, -1, getdate()))  
  
CREATE PROC [dbo].[WET_R_PRODUCT_ALL_GET_MAX_SERIAL] --WET_R_PRODUCT_ALL_GET_MAX_SERIAL '12','2019','PT-VMZ50U7-V4','PT'  
  
  @MONTH INT ,  
 @YEAR INT ,  
 @STR_PROCESS_FACTORY  nvarchar(30),  
 @CATEGORY_ID nvarchar(50)  
 AS  
  
    
  
    
  Declare @current_time datetime   
  set @current_time = cast (CAST(@YEAR as nvarchar) +'-'+CAST (@MONTH as nvarchar)+ '-01 00:00:01'  as datetime)  
  
  --minh edit 03-2020  
   declare @ck_thang int  
  declare @ck_nam int  
  
  declare @thangtruoc int  
  declare @namtruong int  
  
  declare @thanghientai int  
  declare @namhientai int  
  
  set @thanghientai = MONTH(getdate())  
  set @namhientai = year(GETDATE())  
  if(@MONTH = 1)  
   begin   
   set @ck_thang = 12   
   set @ck_nam = @YEAR-1  
   end  
 else  
  begin  
   --set @ck_thang = @thanghientai - 1  
   set @ck_thang = @MONTH - 1  
   set @ck_nam = @YEAR  
  end  
  
  print @ck_thang  
  print @ck_nam  
  
  
  
  declare  @MAX_SERI  nvarchar(50)   
   
 set  @MAX_SERI  = (select MAX(STR_SERIAL) from view_AllProduct   
     where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and MONTH(TMR_DATE)=@ck_thang and year(TMR_DATE)=@ck_nam )  --and TMR_DATE < @current_time  
   IF @MAX_SERI IS NULL   
    set @MAX_SERI =0  
  
   SELECT   @MAX_SERI   
  
  
  
    
 -- declare  @MAX_SERI  nvarchar(50)  
 --set  @MAX_SERI  = (select MAX(STR_SERIAL) from view_AllProduct   
 -- where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and TMR_DATE<@current_time and CATEGORY_ID=@category_id)  
 --IF @MAX_SERI IS NULL   
 -- set @MAX_SERI =0  
  
 --SELECT   @MAX_SERI   
 --print @current_time  


  SQL Server parse and compile time: 
   CPU time = 468 ms, elapsed time = 750 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.
11

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.
2026

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 6561 ms,  elapsed time = 20478 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

(1 row affected)

 SQL Server Execution Times:
   CPU time = 0 ms,  elapsed time = 0 ms.

 SQL Server Execution Times:
   CPU time = 7029 ms,  elapsed time = 21229 ms.

Completion time: 2026-12-04T09:52:22.5605793+07:00

  
  
