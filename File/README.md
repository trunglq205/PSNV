Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE proc [dbo].[PartCard_PCB_Add_new]
@Model as nvarchar(50),
@Line as nvarchar(50),
@Product_Date as Datetime,
@Quantity as float,
@Create_user as nvarchar(50),
@LotNo as nvarchar(50)
--@Plant as nvarchar(10)
as
begin

	Declare @Plant as nvarchar(10)
	Select @Plant=Plant from tblMasterModel_SMT where Model =@Model 
	if not exists(select * from PartCard_PCB where Model =@Model and Line =@Line and Product_Date =@Product_Date and LotNo=@LotNo and Plant = @Plant   )

	Insert into PartCard_PCB(Model,Line,Product_Date,Quantity,Create_user,Create_date,LotNo ,Plant ) 
				values (@Model ,@Line ,@Product_Date ,@Quantity,@Create_user,getdate(),@LotNo,@Plant )

	else

	Update PartCard_PCB set Quantity =@Quantity,Update_user =@Create_user,Update_date =getdate(),Plant =@Plant
							where  Model =@Model and Line =@Line and Product_Date =@Product_Date and LotNo=@LotNo and Plant=@Plant 
	

end


Completion time: 2026-12-25T13:54:26.9734785+07:00
