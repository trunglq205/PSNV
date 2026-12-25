Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE proc [dbo].[procPartCard_ROM_Add]
@LotNo as nvarchar(20),
@Model as nvarchar(30),
@Line as nvarchar(30),
@Product_Date as Datetime,
@Material as nvarchar(30),
@Quantity as float,
@Create_user as nvarchar(10),
@Plant as nvarchar(10),
@Category as nvarchar(10)
as
begin
	--10.03.2023 minh edit sotred
	---old khong co cot material, plan, cate, real
	--if not exists(select * from tblPartCard_ROM 
	--						where Model =@Model and Line =@Line and Product_Date =@Product_Date and 
	--						Material=@Material and LotNo=@LotNo and Plant=@Plant)
	--	begin
	--	INSERT INTO [dbo].[tblPartCard_ROM]
 --          ([LotNo]
 --          ,[Product_Date]
 --          ,[Model]
 --          ,[Material]
 --          ,[Quantity]
 --          ,[Line]
 --          ,[Create_Date]
 --          ,[Create_User]
	--	   ,[sReelID]
	--	   ,Plant
	--	   ,Category
	--	   ,Status)
	--	 VALUES
	--		   (@LotNo
	--		   ,@Product_Date
	--		   ,@Model
	--		   ,@Material
	--		   ,@Quantity
	--		   ,@Line
	--		   ,GETDATE()
	--		   ,@Create_user
	--		   ,dbo.GetReelID_ROM(@Category, @Product_Date)
	--		   ,@Plant
	--		   ,@Category
	--		   ,0)
	--end
	--else
	--begin
	--	Update [tblPartCard_ROM] set Quantity =@Quantity,Update_user =@Create_user,Update_date =getdate()
	--	where  Model =@Model and Line =@Line and Product_Date =@Product_Date and 
	--						Material=@Material and LotNo=@LotNo  and Plant=@Plant
	--end


	--create :10.03.2023 minh edit sotred
	-- add new cate VV01
	if not exists(select * from tblPartCard_ROM 
							where Model =@Model and Product_Date =@Product_Date and LotNo=@LotNo )
	begin
		INSERT INTO [dbo].[tblPartCard_ROM]
           ([LotNo]
           ,[Product_Date]
           ,[Model]
           ,[Quantity]
           ,[Create_Date]
           ,[Create_User]
		   ,Status
		   ,info
		   ,Line)
		 VALUES
			   (@LotNo
			   ,@Product_Date
			   ,@Model
			   ,@Quantity
			   ,GETDATE()
			   ,@Create_user
			   ,0
			   ,@LotNo + ';' + convert(nvarchar(20),@Product_Date)  + ';' + @Model
			   ,@Line)
	end
	else
	begin
		Update [tblPartCard_ROM] set Quantity =@Quantity,Update_user =@Create_user,Update_date =getdate(),Line=@Line

		where   Model =@Model and Product_Date =@Product_Date and LotNo=@LotNo
	end

end


Completion time: 2026-12-25T16:06:47.1678029+07:00
