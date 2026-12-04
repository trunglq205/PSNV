  
  
--select MONTH( DATEADD(month, -1, getdate()))  
  
CREATE PROC [dbo].[WET_R_PRODUCT_ALL_GET_MAX_SERIAL_09072020] --WET_R_PRODUCT_ALL_GET_MAX_SERIAL_09072020 '6','2022','NE-1027EYG-V4','MW'  
  
  @MONTH INT ,  
 @YEAR INT ,  
 @STR_PROCESS_FACTORY  nvarchar(30),  
 @CATEGORY_ID nvarchar(50)  
 AS  
  
 declare  @MAX_SERI  nvarchar(50)  
 --Declare @current_time datetime  
 Declare @current_time nvarchar(100)  
 set @current_time = cast (CAST(@YEAR as nvarchar) +'-'+CAST (@MONTH as nvarchar)+ '-01 00:00:01'  as datetime)  
   
 print  @current_time  
  
 declare @ck_thang int  
 declare @ck_nam int  
  
 declare @thangtruoc int  
 declare @namtruong int  
  
 declare @thanghientai int  
 declare @namhientai int  
  
 set @thanghientai = MONTH(getdate())  
 set @namhientai = year(GETDATE())  
 if(@thanghientai = 1)  
  begin   
  set @ck_thang = 12   
  set @ck_nam = @namhientai-1  
  end  
else  
 begin  
  set @ck_thang = @thanghientai - 1  
  set @ck_nam = @namhientai  
 end  
  
 print @ck_thang  
 print @ck_nam  
   
  
 if(@CATEGORY_ID='PT')   --GA2360259   GA+nam+thang+chuky+unit no: 0259  
  begin      
    set  @MAX_SERI  = (select top 1 STR_SERIAL from Weight_PT  
     where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and convert(date,TMR_DATE)<@current_time order by right(STR_SERIAL,7) desc )   
   IF @MAX_SERI IS NULL   
    set @MAX_SERI =0  
  
   SELECT   @MAX_SERI   
  end  
else if(@CATEGORY_ID='MW')   --5C42--20   --  unitno:  1495  
begin       
  print 'MW'  
  set  @MAX_SERI  = (select top 1 STR_SERIAL from Weight_MW where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and convert(date,TMR_DATE)<@current_time order by right(STR_SERIAL,4) desc )   
 IF @MAX_SERI IS NULL   
  set @MAX_SERI =0  
  
 SELECT   @MAX_SERI   
   
 end  
else if(@CATEGORY_ID='TV')   --23.03.2023  add new Cate TV  
 begin       
  print 'TV'  
  set  @MAX_SERI  = (select top 1 STR_SERIAL from Weight_TV where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and convert(date,TMR_DATE)<@current_time order by right(STR_SERIAL,4) desc )   
 IF @MAX_SERI IS NULL   
  set @MAX_SERI =0  
  
 SELECT   @MAX_SERI   
   
 end  
 else if(@CATEGORY_ID='DSC')     
 begin       
  --print 'TV'  
  set  @MAX_SERI  = (select top 1 STR_SERIAL FROM [WeightSys].[dbo].[Weight_CAM] where REPLACE(STR_PROCESS_FACTORY,'-V4','') not in (select  ModelName FROM [WeightSys].[dbo].[Cam_mater_SP]) AND STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and convert(date,TMR
_DATE)<@current_time order by right(STR_SERIAL,4) desc )   
 IF @MAX_SERI IS NULL   
  set @MAX_SERI =0  
  
 SELECT   @MAX_SERI   
   
 end  
else  
  begin     
   
   
    
  set  @MAX_SERI  = (select top 1 STR_SERIAL from view_AllProduct   
   where STR_PROCESS_FACTORY=@STR_PROCESS_FACTORY and convert(date,TMR_DATE)<@current_time and CATEGORY_ID=@category_id order by right(STR_SERIAL,6) desc )  
  
  IF @MAX_SERI IS NULL   
   set @MAX_SERI =0  
  
  SELECT   @MAX_SERI   
    
     
  end  
