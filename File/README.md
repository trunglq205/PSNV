ObjName
--------------------------------------------------------------------------------------------------------------------------------
SearchDAInv
Insert_Position_FreeLocation
DeleteMultipleInvoice
INVOICE_DETAIL_Add
CountGetInvoiceNoBarcode
INVOICE_DETAIL_ITEM_Add
SearchDAInv_M
Update_Quantity_DA_INVOCIE_Item_Detail
GetInvoiceDetailByInvoiceDetailID
GetInvoiceDetailByInvoiceNo
GetInvoiceNoBarcode
CreateReceivingCardByDAInvID
PreviewCreateReceivingCard
DeleteDeliveryPlan
GetDAAndInvoiceWithBarcode
DeleteInvoiceNotYetGR
GetAllGoodReceipt_AddNewField

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Created: 8/12/2023
-- Author: tu.nguyenthe
CREATE PROCEDURE [dbo].[INVOICE_DETAIL_ITEM_Add] @UserId NVARCHAR(10)
	,@InvoiceDetailItems NVARCHAR(MAX)
	,@InvoiceDetailID BIGINT
AS
BEGIN TRY
	BEGIN TRANSACTION;

	DECLARE @InsertedID TABLE (InvoiceItemDetailID BIGINT);

	MERGE INTO [dbo].[tblInvoiceItemDetail] AS target
	USING (
		SELECT jsonValues.InvoiceItem
			,jsonValues.PONo
			,jsonValues.POItem
			,jsonValues.PlanQuantity
			,jsonValues.Status
		FROM OPENJSON(@InvoiceDetailItems) WITH (
				InvoiceItem NVARCHAR(10) '$.InvoiceItem'
				,PONo NVARCHAR(30) '$.PONo'
				,POItem NVARCHAR(10) '$.POItem'
				,PlanQuantity FLOAT '$.PlanQuantity'
				,Status TINYINT '$.Status'
				) AS jsonValues
		) AS source
		ON target.InvoiceItem = source.InvoiceItem
			AND target.PONo = source.PONo
			AND target.POItem = source.POItem
			AND target.InvoiceDetailID = @InvoiceDetailID
	WHEN MATCHED  
		THEN
			UPDATE
			SET target.UpdatedDate = GETDATE()
				,target.UpdatedBy = @UserId
				,target.PlanQuantity = source.PlanQuantity
				,target.Status = source.Status
	WHEN NOT MATCHED
		THEN
			INSERT (
				InvoiceDetailID
				,InvoiceItem
				,PONo
				,PlanQuantity
				,ActualQuantity
				,STATUS
				,CreatedDate
				,CreatedBy
				,UpdatedDate
				,UpdatedBy
				,POItem
				)
			VALUES (
				@InvoiceDetailID
				,source.InvoiceItem
				,source.PONo
				,source.PlanQuantity
				,0
				,0
				,GETDATE()
				,@UserId -- Thêm giá trị mong muốn cho CreatedBy
				,NULL
				,NULL
				,source.POItem
				)
	OUTPUT inserted.InvoiceItemDetailID
	INTO @InsertedID;

	UPDATE tblInvoiceDetail
	SET TotalQuantity = ISNULL((
				SELECT SUM(d.PlanQuantity)
				FROM tblInvoiceItemDetail d
				WHERE d.InvoiceDetailID = @InvoiceDetailID
				), 0)
	WHERE InvoiceDetailID = @InvoiceDetailID;

	SELECT (
			ISNULL((SELECT TOP 1 InvoiceItemDetailID FROM @InsertedID), 0)
			) AS ID;

	-- Commit
	COMMIT TRANSACTION;
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0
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

ReceivingCardID      Material                                           TotalQuantity          CurrentQuantity        Status CreatedDate             CreatedBy
-------------------- -------------------------------------------------- ---------------------- ---------------------- ------ ----------------------- ----------
213425               H0J138500007                                       34000                  34000                  0      2025-05-07 09:35:38.490 2010543
213427               H0J138500010                                       5000                   5000                   0      2025-05-07 09:35:59.570 2010543


Completion time: 2026-12-16T14:54:50.0244500+07:00
