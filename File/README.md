Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE PROCEDURE [dbo].[Update_IQC_MCS_TEMP]
	
AS
BEGIN

declare @barcode as nvarchar(4000)
declare @barcodeBox as nvarchar(4000)
declare @qty as nvarchar(50)
declare @typeIQC as nvarchar(50)


declare @rcid  as bigint
declare @material as nvarchar(50)
declare @sloc as nvarchar(10)
declare @plant as nvarchar(10)

declare @DA as nvarchar(50)
declare @vender as nvarchar(50)
declare @deliverydate as nvarchar(50)  -- de y dieu kien nay o 2 bang receving card & bang free location

SET XACT_ABORT ON
	BEGIN TRAN
	BEGIN TRY
	---- bat dau job ---

	--select barcode,barcodeBox,qty,typeIQC FROM [SWMS_DEV].[dbo].[DM_IQC_TEMP] where CONVERT(date,CreateDate)=CONVERT(date,GETDATE()) and Export_flag=0
	
	if exists(select barcode,barcodeBox,qty,typeIQC FROM [SWMS_DEV].[dbo].[DM_IQC_TEMP] where CONVERT(date,CreateDate)=CONVERT(date,GETDATE()) and Export_flag=0)  --CONVERT(date,GETDATE())
	begin
		DECLARE test311 CURSOR  FOR
		---fix 1  ==> lay 1 gia tri bang tem de tru  (OK)  --> khong tru double tren SWMS 30.07.2025
		select distinct barcode,barcodeBox,qty,typeIQC FROM [SWMS_DEV].[dbo].[DM_IQC_TEMP] where CONVERT(date,CreateDate)=CONVERT(date,GETDATE()) and Export_flag=0 --order by CreateDate asc  --'2025-05-06'

		OPEN test311
		FETCH NEXT FROM test311 INTO @barcode, @barcodeBox, @qty, @typeIQC
			WHILE @@FETCH_STATUS = 0
			begin
			select @rcid=ReceivingCardID,@material=Material,@sloc=Sloc,@plant=Plant,@DA=DAInvNo,@vender=VendorCode,@deliverydate=ReceivingCardDate from tblReceivingCard WHERE Barcode=@barcode

			--print @rcid
			--print @barcodeBox
			---@typeIQC ='all'  truong hop danh ca cot so luong Rohs va ca so luong normal cung 1 luc
			--String qtytong = (double.parse(qtyRosh) + double.parse(SLNG)).toString();			
			if(@typeIQC='NGLOT')
			begin
				--buoc 1: update bang => freelocation		
				update DM_FreeLocation set QtyNG=Qty,QCstarttime=GETDATE(),QCstarttime2=GETDATE() where mahang=@material and Vender=@vender and (DANo=@DA or Invoice=@DA) and CONVERT(Date,DeliveryDate)=CONVERT(date,@deliverydate)

				--buoc 2: update bang => tblReceivingCard
				UPDATE tblReceivingCard SET CurrentQuantity = 0 WHERE Barcode IN (select Barcode from DM_FreeLocation where mahang=@material and Vender=@vender and (DANo=@DA or Invoice=@DA) and CONVERT(Date,DeliveryDate)=CONVERT(date,@deliverydate))

				--buoc 3: update kho bang detail = 0
				UPDATE tblReceivingCardDetail SET CurrentQuantity = 0 WHERE ReceivingCardID in (
				select ReceivingCardID from tblReceivingCard WHERE Barcode IN (select Barcode from DM_FreeLocation where mahang=@material and Vender=@vender and (DANo=@DA or Invoice=@DA) and CONVERT(Date,DeliveryDate)=CONVERT(date,@deliverydate))
				) --and Status=0

				--update trang thai bang tam neu thanh cong!
				update [SWMS_DEV].[dbo].[DM_IQC_TEMP] set Export_flag=1 where barcode=@barcode and barcodeBox=@barcodeBox and typeIQC='NGLOT'

				--save history
				INSERT INTO tblStorageTicketDetail (Material,Plant,Sloc,StoreQuantity,ReasonOutStorage,STATUS,Stock,ActionStatus,CreatedBy,CreatedDate,UpdatedBy,UpdatedDate)
				VALUES (@material,@plant,@sloc,@qty,'IQC Check NGLOT',0,'',1,'IQC',GETDATE(),'IQC',GETDATE())

			end
			else  ----if(@typeIQC ='rohs' or @typeIQC ='Sample' or @typeIQC ='all' or @typeIQC ='NG' or @typeIQC ='RC_1N')			
			begin				
				--buoc 1:
				UPDATE tblReceivingCard SET CurrentQuantity = CurrentQuantity - cast(@qty as float) WHERE Barcode=@barcode --and Status=0
				--buoc 2 : update kho bang detail
				if(@barcodeBox <> '')
				begin													
					UPDATE tblReceivingCardDetail SET CurrentQuantity = CurrentQuantity - cast(@qty as float) WHERE Barcode = @barcodebox and ReceivingCardID = @rcid --and Status=0								
				end
				--buoc 3: update trang thai bang tam neu thanh cong!
				update [SWMS_DEV].[dbo].[DM_IQC_TEMP] set Export_flag=1 where barcode=@barcode and barcodeBox=@barcodeBox and typeIQC=@typeIQC

				--luu history
				INSERT INTO tblStorageTicketDetail (Material,Plant,Sloc,StoreQuantity,ReasonOutStorage,STATUS,Stock,ActionStatus,CreatedBy,CreatedDate,UpdatedBy,UpdatedDate)
				VALUES (@material,@plant,@sloc,@qty,'QC Check Sample 2',0,'',1,'IQC',GETDATE(),'IQC',GETDATE())

			end
				
			FETCH NEXT FROM test311 INTO @barcode, @barcodeBox, @qty, @typeIQC
			end

		CLOSE test311 --đóng con trỏ
		DEALLOCATE test311 -- giải phóng con trỏ		

		select 1
	end
	else
	begin
		--khong thuc hien gi
		select 0
	end

	
	 ----- end job ----
 COMMIT
	END TRY
	BEGIN CATCH
	   ROLLBACK
	   DECLARE @ErrorMessage VARCHAR(2000)
	   SELECT @ErrorMessage = 'Lỗi: ' + ERROR_MESSAGE()
	   RAISERROR(@ErrorMessage, 16, 1)
	END CATCH


END

last_execution_time     execution_count      ObjName                                                                                                                          SqlText
----------------------- -------------------- -------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
2026-12-02 08:57:10.980 1                    Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.963 76495                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.963 76512                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 67219                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 76809                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 73832                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 42360                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.960 10968                Update_Quantity_RC_Detail                                                                                                        
CREATE PROCEDURE [dbo].[Update_Quantity_RC_Detail] 
@isLoop bit,
@kittingCardId bigint,
@kittingListDetailId bigint,
@jsondata NVARCHAR(max),
@rcid NVARCHAR(max),
@quantity float,
@jsonPickedQty NVARCHAR(max),
@material nvarchar(50),
@userid nva
2026-12-02 08:57:10.213 23                   Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.213 42527                Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.213 42318                Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.150 6893                 Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.150 42528                Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.110 2                    Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle
2026-12-02 08:57:10.110 18946                Insert_Position_FreeLocation                                                                                                     
CREATE PROCEDURE [dbo].[Insert_Position_FreeLocation] --Insert_Position_FreeLocation 'PL40','2200000054;VE005;PNPK3188001ZB/V1;VC01;2140;50;01/17/2022;S','2012757','01/17/2022','2200000054','PNPK3188001ZB/V1','','VE005','VC01','2140','','50'
	@codePalle

(20 rows affected)


Completion time: 2026-12-02T09:00:56.2427569+07:00
