Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- =============================================
-- Author:		tu.nguyenthe
-- Create date: 21/11/2023
-- Description:	Create New Create Receiving Card
-- =============================================
CREATE PROCEDURE [dbo].[CreateReceivingCard] @jsonData NVARCHAR(MAX)
,@isClone bit
	,@isDatePrint BIT
AS
BEGIN TRY
	-- Query
	BEGIN TRANSACTION;
	DECLARE @InsertedRows TABLE (
    ReceivingCardID BIGINT
  
);
	INSERT INTO [dbo].[tblReceivingCard] (
		[ReceivingType]
		,[ReceivingCardTime]
		,[Reason]
		,[Plant]
		,[ReceivingCardDate]
		,[Urgent]
		,[ULCOC]
		,[Material]
		,[MaterialType]
		,[MaterialFrequency]
		,[Sloc]
		,[CodeDate]
		,[TotalQuantity]
		,[CurrentQuantity]
		,[BoxQuantity]
		,[SamplingCheck]
		,[RohsCheck]
		,[DAInvNo]
		,[VendorCode]
		,[VendorName]
		,[PL]
		,[Rohs]
		,[Barcode]
		,[Status]
		,[CreatedDate]
		,[CreatedBy]
		,[UpdatedDate]
		,[UpdatedBy]
		,[HaveBarcode]
		,[DAInvDetailId]
		,[DAInvId]
		,[PlanOrderNumber]
		,[Category]
		,[QtyDAInv]
		,[TemporaryAreaCode]
		)
	 OUTPUT INSERTED.ReceivingCardID INTO @InsertedRows (ReceivingCardID)
	SELECT ReceivingType
		,ReceivingCardTime
		,Reason
		,Plant
		,CASE 
			WHEN @isDatePrint = 1
				THEN GETDATE()
			ELSE CONVERT(DATE, ReceivingCardDate)
			END AS ReceivingCardDate
		,Urgent
		,ULCOC
		,Material
		,MaterialType
		,MaterialFrequency
		,Sloc
		,CodeDate
		,TotalQuantity
		,CurrentQuantity
		,BoxQuantity
		,SamplingCheck
		,RohsCheck
		,DAInvNo
		,VendorCode
		,VendorName
		,PL
		,Rohs
		,Barcode
		,(CASE 
        WHEN @isClone = 1 THEN 0
        ELSE 1
    END) AS [Status]
		,GETDATE() AS CreatedDate
		,CreatedBy
		,NULL AS UpdatedDate
		,NULL AS UpdatedBy
		,HaveBarcode
		,DAInvDetailId
		,DAInvId
		,PlanOrderNumber
		,Category
		,QtyDAInv
		,'notyet' AS TemporaryAreaCode
	FROM OPENJSON(@jsonData) WITH (
			ReceivingCardTime NVARCHAR(10) '$.ReceivingCardTime'
			,ReceivingCardDate DATE '$.ReceivingCardDate'
			,ReceivingType TINYINT '$.ReceivingType'
			,Plant NVARCHAR(10) '$.Plant'
			,Urgent NVARCHAR(10) '$.Urgent'
			,ULCOC NVARCHAR(10) '$.ULCOC'
			,Material NVARCHAR(50) '$.Material'
			,MaterialType NVARCHAR(20) '$.MaterialType'
			,MaterialFrequency NVARCHAR(20) '$.MaterialFrequency'
			,Sloc NVARCHAR(10) '$.Sloc'
			,Barcode NVARCHAR(4000) '$.Barcode'
			,CodeDate NVARCHAR(8) '$.CodeDate'
			,TotalQuantity FLOAT '$.TotalQuantity'
			,CurrentQuantity FLOAT '$.CurrentQuantity'
			,BoxQuantity INT '$.BoxQuantity'
			,SamplingCheck TINYINT '$.SamplingCheck'
			,RohsCheck TINYINT '$.RohsCheck'
			,DAInvNo NVARCHAR(50) '$.DAInvNo'
			,VendorCode NVARCHAR(50) '$.VendorCode'
			,VendorName NVARCHAR(1000) '$.VendorName'
			,PL NVARCHAR(10) '$.PL'
			,Rohs NVARCHAR(10) '$.Rohs'
			,CreatedBy NVARCHAR(10) '$.CreatedBy'
			,UpdatedDate DATETIME '$.UpdatedDate'
			,UpdatedBy NVARCHAR(10) '$.UpdatedBy'
			,HaveBarcode BIT '$.HaveBarcode'
			,DAInvDetailId BIGINT '$.DAInvDetailId'
			,DAInvId BIGINT '$.DAInvId'
			,Reason NVARCHAR(20) '$.Reason'
			,PlanOrderNumber NVARCHAR(4000) '$.PlanOrderNumber'
			,Category NVARCHAR(50) '$.Category'
			,QtyDAInv FLOAT '$.QtyDAInv'
			) AS jsonValues;

IF(@isClone = 1)
begin
   DECLARE @materialMain NVARCHAR(50);
    DECLARE @plant NVARCHAR(50);
    DECLARE @sloc NVARCHAR(50);
	 DECLARE @uid NVARCHAR(50);
	  DECLARE @qtyHis float;

	  select @materialMain = Material,@plant = Plant,@sloc = Sloc,@uid = CreatedBy,@qtyHis = CurrentQuantity from tblReceivingCard where ReceivingCardID in (select r.ReceivingCardID from @InsertedRows r)
 EXEC dbo.CreateStorageTicketDetail 
        @material = @materialMain,
        @sloc = @sloc,
        @plant = @plant,
        @quantity = @qtyHis,
        @actionStatus = 0,
        @reasonOutStorage ='Tách RC Return',
        @userId = @uid;
end
select * from tblReceivingCard where   ReceivingCardID in (select r.ReceivingCardID from @InsertedRows r)

	-- Commit
	COMMIT TRANSACTION;
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0
		-- Rollback
		ROLLBACK TRANSACTION

	DECLARE @ErrorMessage NVARCHAR(4000);
	DECLARE @ErrorSeverity INT;
	DECLARE @ErrorState INT;

	SELECT @ErrorMessage = ERROR_MESSAGE()
		,@ErrorSeverity = ERROR_SEVERITY()
		,@ErrorState = ERROR_STATE();

	RAISERROR (
			@ErrorMessage
			,@ErrorSeverity
			,@ErrorState
			);
END CATCH;



Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- =============================================
-- Author:		tu.nguyenthe
-- =============================================
CREATE PROCEDURE [dbo].[UpdateQuantityForReveivingCardNew]
	-- Add the parameters for the stored procedure here
	@totalQuantity float,
	@currentQuantity float,
	@box int,
	@id bigint,
	@barcode nvarchar(MAX),
	@havebarcode tinyint,
	@planOrder nvarchar(4000),
	@userid nvarchar(10)
AS

BEGIN TRY
	BEGIN TRANSACTION;
	--UPDATE tblReceivingCard
	--SET Barcode = CAST(ReceivingCardID AS NVARCHAR) + SUBSTRING(Barcode, CHARINDEX(';', Barcode), LEN(Barcode))
	--WHERE CAST(ReceivingCardID AS NVARCHAR) <> SUBSTRING(Barcode, 1, CHARINDEX(';', Barcode) - 1);
	UPDATE tblReceivingCard SET Barcode = CAST(ReceivingCardID AS NVARCHAR) + SUBSTRING(Barcode, CHARINDEX(';', Barcode), LEN(Barcode))
	WHERE CAST(ReceivingCardID AS NVARCHAR) <> SUBSTRING(Barcode, 1,CASE WHEN CHARINDEX(';', Barcode) > 0 THEN CHARINDEX(';', Barcode) - 1 ELSE 0 END)
  AND CHARINDEX(';', Barcode) > 0;
  -- Commit
    -- Query

	-- Update lích sử recheck

	INSERT INTO DM_FreeLocation ([mahang]
           ,[vitri]
           ,[thutu]
           ,[Trangthai]
           ,[Barcode]
           ,[Plant]
           ,[DeliveryDate]
           ,[DANo]
           ,[PONo]
           ,[Vender]
           ,[Qty]
           ,[QtyCheck]
           ,[Qtytest]
           ,[QtyNG]
           ,[QtyNG2]
           ,[QtySampleRohs]
           ,[ErrorName]
           ,[ErrorName2]
           ,[Invoice]
           ,[Ctrlkey]
           ,[CtrlT]
           ,[sloc]
           ,[Lotdate]
           ,[Note_urgent]
           ,[LocationStorage]
           ,[Userid]
           ,[Dateinsert]
           ,[TTcheck]
           ,[TTcheck2]
           ,[ParallelStatus]
           ,[ParallelStatus2]
           ,[ParallelStatus3]
           ,[ParallelStatus4]
           ,[TypeQCC]
           ,[CateQC]
           ,[QCstarttime]
           ,[QCstarttime2]
           ,[Userchecked]
           ,[Userchecked2]
           ,[QCendtime]
           ,[QCendtime2]
           ,[Userfinished]
           ,[Userfinished2]
           ,[Ketqua]
           ,[Ketqua2]
           ,[StatusReturnMCS]
           ,[StatusHuyCheck]
           ,[UserHuyCheck]
           ,[StatusStorage]
           ,[StatusSplitQty]
           ,[Comments]
           ,[Comments2]
           ,[StatusGroupCode]
           ,[GroupCodeName]
           ,[StatusInvoice]
           ,[Levelchecking]
           ,[TimeStorage]
           ,[Statushuycheck2]
           ,[Statushuycheck3]
           ,[Timehuycheck]
           ,[QtydeleteSpl]
           ,[QtydeleteRohs]
           ,[Recheck]
           ,[Recheckid]
           ,[barcodebox]
           ,[export_flag]
           ,[export_time]
           ,[exportNG_flag]
           ,[exportNG_time]
           ,[Recheck_StockNG])
	SELECT [mahang]
           ,[vitri]
           ,[thutu]
           ,[Trangthai]
           ,[Barcode]
           ,[Plant]
           ,[DeliveryDate]
           ,[DANo]
           ,[PONo]
           ,[Vender]
           ,[Qty]
           ,[QtyCheck]
           ,[Qtytest]
           ,[QtyNG]
           ,[QtyNG2]
           ,[QtySampleRohs]
           ,[ErrorName]
           ,[ErrorName2]
           ,[Invoice]
           ,[Ctrlkey]
           ,[CtrlT]
           ,[sloc]
           ,[Lotdate]
           ,[Note_urgent]
           ,[LocationStorage]
           ,[Userid]
           ,[Dateinsert]
           ,[TTcheck]
           ,[TTcheck2]
           ,[ParallelStatus]
           ,[ParallelStatus2]
           ,[ParallelStatus3]
           ,[ParallelStatus4]
           ,[TypeQCC]
           ,[CateQC]
           ,[QCstarttime]
           ,[QCstarttime2]
           ,[Userchecked]
           ,[Userchecked2]
           ,[QCendtime]
           ,[QCendtime2]
           ,[Userfinished]
           ,[Userfinished2]
           ,[Ketqua]
           ,[Ketqua2]
           ,[StatusReturnMCS]
           ,[StatusHuyCheck]
           ,[UserHuyCheck]
           ,[StatusStorage]
           ,[StatusSplitQty]
           ,[Comments]
           ,[Comments2]
           ,[StatusGroupCode]
           ,[GroupCodeName]
           ,[StatusInvoice]
           ,[Levelchecking]
           ,[TimeStorage]
           ,[Statushuycheck2]
           ,[Statushuycheck3]
           ,[Timehuycheck]
           ,[QtydeleteSpl]
           ,[QtydeleteRohs]
           ,[Recheck]
           ,[Recheckid]
           ,[barcodebox]
           ,[export_flag]
           ,[export_time]
           ,[exportNG_flag]
           ,[exportNG_time]
           ,[Recheck_StockNG]
	FROM DM_FreeLocation 
	WHERE vitri = 'Hang1Nam' 
	AND Barcode = (SELECT top 1 Barcode 
                  FROM tblReceivingCard 
                  WHERE ReceivingCardID = @id 
                    AND Status <> 1);



	declare @newbarcode nvarchar(200)
	declare @newplan varchar(100)



	SELECT TOP 1 @newbarcode = Barcode, @newplan = Plant
	FROM tblReceivingCard
	WHERE Reason = 'FromRC:' + CONVERT(VARCHAR(10), @id) order by ReceivingCardID desc;




	Declare @newid bigint
	select top 1 @newid = ID from DM_FreeLocation where vitri = 'Hang1Nam' and Barcode = (SELECT top 1 Barcode  FROM tblReceivingCard  WHERE ReceivingCardID = @id  AND Status <> 1) order by ID desc
	Update DM_FreeLocation set Barcode = @newbarcode, Plant = @newplan, Userid = '111111' where ID = @newid and vitri = 'Hang1Nam' 


	-- Kết thúc update recheck


	--Tuấn Anh sửa
	 declare @material nvarchar(50)
		 declare @plant nvarchar(50)
		 declare @sloc nvarchar(50)
		 declare @currentqty float
		 declare @qty float



	if(@currentQuantity <= 0)
	begin


		


		 select @material = Material, @plant = Plant,@sloc = Sloc, @currentqty = CurrentQuantity from dbo.tblReceivingCard WHERE ReceivingCardID = @id AND Status <> 1;

		 set @qty = @currentqty - @currentQuantity

		 INSERT INTO tblStorageTicketDetail (Material,Plant,Sloc,StoreQuantity,ReasonOutStorage,STATUS,Stock,ActionStatus,CreatedBy,CreatedDate,UpdatedBy,UpdatedDate)
		VALUES (
			@material
			,@plant
			,@sloc
			,@qty
			,'Split RC'
			,0
			,@currentQuantity
			,1
			,'MCS'
			,GETDATE()
			,'MCS'
			,GETDATE()
			)
		
		

		Update dbo.tblReceivingCardDetail set Status = 1, UpdatedBy = '1111111' where ReceivingCardID = @id
		UPDATE dbo.tblReceivingCard
		SET CurrentQuantity = @currentQuantity,TotalQuantity = @totalQuantity, PlanOrderNumber = @planOrder,BoxQuantity =@box,
		Barcode = @barcode, HaveBarcode = @havebarcode,UpdatedBy = @userid, UpdatedDate = GETDATE(), Status = 1
		OUTPUT INSERTED.*
		WHERE ReceivingCardID = @id AND Status <> 1;







	end
	else 
	begin
		--update  dbo.tblReceivingCardDetail set Status = 1, UpdatedBy = '1111111' where  ReceivingCardID <>  @id and  ReceivingCardID in  (select ReceivingCardID from dbo.tblReceivingCard where Reason like '%'+'FromRC:' +  convert(varchar,@id) + '%')

		-- update  dbo.tblReceivingCardDetail set Status = 1, UpdatedBy = '1111111' where ReceivingCardID <>  @id and Barcode in ( SELECT [Barcode] FROM dbo.tblReceivingCardDetail where  ReceivingCardID = @id and Status = 0)




	


		 select @material = Material, @plant = Plant,@sloc = Sloc, @currentqty = CurrentQuantity from dbo.tblReceivingCard WHERE ReceivingCardID = @id AND Status <> 1;

		 set @qty = @currentqty - @currentQuantity

		 INSERT INTO tblStorageTicketDetail (Material,Plant,Sloc,StoreQuantity,ReasonOutStorage,STATUS,Stock,ActionStatus,CreatedBy,CreatedDate,UpdatedBy,UpdatedDate)
		VALUES (
			@material
			,@plant
			,@sloc
			,@qty
			,'Split RC'
			,0
			,@currentQuantity
			,1
			,'MCS'
			,GETDATE()
			,'MCS'
			,GETDATE()
			)





		UPDATE dbo.tblReceivingCard
	    SET CurrentQuantity = @currentQuantity,TotalQuantity = @totalQuantity, PlanOrderNumber = @planOrder,BoxQuantity =@box,
	    Barcode = @barcode, HaveBarcode = @havebarcode,UpdatedBy = @userid, UpdatedDate = GETDATE()
	    OUTPUT INSERTED.*
	    WHERE ReceivingCardID = @id AND Status <> 1;
	end


	--Nguyên bản trước khi Tuấn Anh sửa
	--UPDATE dbo.tblReceivingCard
	--SET CurrentQuantity = @currentQuantity,TotalQuantity = @totalQuantity, PlanOrderNumber = @planOrder,BoxQuantity =@box,
	--Barcode = @barcode, HaveBarcode = @havebarcode,UpdatedBy = @userid, UpdatedDate = GETDATE()
	--OUTPUT INSERTED.*
	--WHERE ReceivingCardID = @id AND Status <> 1;




    COMMIT TRANSACTION;
   
END TRY
BEGIN CATCH
	IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION

    DECLARE @ErrorMessage NVARCHAR(4000);  
    DECLARE @ErrorSeverity INT;  
    DECLARE @ErrorState INT;  


    SELECT   
       @ErrorMessage = ERROR_MESSAGE(),  
       @ErrorSeverity = ERROR_SEVERITY(),  
       @ErrorState = ERROR_STATE(); 
	   

    RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);  
END CATCH;

name                                                                                                                             Def
-------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

(0 rows affected)

name                                                                                                                             definition
-------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

(0 rows affected)


Completion time: 2026-12-02T08:49:26.4552456+07:00
