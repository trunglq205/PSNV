  
-- Created: 8/12/2023  
-- Author: tu.nguyenthe  
CREATE PROCEDURE [dbo].[INVOICE_DETAIL_Add]   
     @UserId NVARCHAR(10)  
 ,@InvoiceDetail NVARCHAR(MAX)  
 ,@InvoiceID bigint  
AS  
BEGIN TRY  
 BEGIN TRANSACTION;  
 DECLARE @InsertedID TABLE (InvoiceDetailID BIGINT);  
 MERGE INTO [dbo].[tblInvoiceDetail] AS target  
 USING (  
  SELECT   
       jsonValues.DeliveryDate  
   ,jsonValues.Plant  
   ,jsonValues.Material  
   ,jsonValues.TotalQuantity  
   ,jsonValues.Sloc  
   ,jsonValues.Unit  
  FROM OPENJSON(@InvoiceDetail) WITH (  
    DeliveryDate DATE '$.DeliveryDate'  
   ,Plant NVARCHAR(10) '$.Plant'  
   ,Material NVARCHAR(50) '$.Material'  
   ,TotalQuantity FLOAT '$.TotalQuantity'  
   ,Sloc NVARCHAR(10) '$.Sloc'  
   ,Unit NVARCHAR(20) '$.Unit'  
    ) AS jsonValues  
  ) AS source  
  ON  target.DeliveryDate = source.DeliveryDate AND  
  target.Plant = source.Plant  
   AND target.Sloc = source.Sloc   
   AND target.Material = source.Material  
   AND target.InvoiceID = @InvoiceID  
 WHEN MATCHED  
  THEN  
   UPDATE  
   SET target.UpdatedDate = GETDATE()  
    ,target.UpdatedBy = @UserId  
    ,target.Unit = source.Unit  
    ,target.TotalQuantity = source.TotalQuantity  
 WHEN NOT MATCHED  
  THEN  
   INSERT (  
    DeliveryDate  
   ,InvoiceID  
   ,Plant  
   ,Material  
   ,TotalQuantity  
   ,TrackingNumber  
   ,TrackingNumberUpdatedDate  
   ,TrackingNumberUpdatedBy  
   ,Status  
   ,CreatedDate  
   ,CreatedBy  
   ,UpdatedDate  
   ,UpdatedBy  
   ,Sloc  
   ,Unit  
    )  
   VALUES (  
    source.DeliveryDate  
    ,@InvoiceID   
    ,source.Plant  
    ,source.Material  
    ,0  
    ,NULL  
       ,NULL   
       ,NULL   
    ,0  
    ,GETDATE()  
    ,@UserId -- Thêm giá trị mong muốn cho CreatedBy  
    ,NULL  
    ,NULL  
    ,source.Sloc  
    ,source.Unit  
    )  
 OUTPUT inserted.InvoiceDetailID INTO @InsertedID;  
  -- Lấy giá trị DAID vào biến đầu ra  
 SELECT (ISNULL((SELECT InvoiceDetailID FROM @InsertedID), 0)) AS ID;  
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
