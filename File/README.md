Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- =============================================
-- Author:		tu.nguenthe
-- =============================================
CREATE PROCEDURE [dbo].[UpdateBarCodeForReceivingCard]
	-- Add the parameters for the stored procedure here
	@barcode nvarchar(4000),
	@id nvarchar(10),
	@userid nvarchar(10)
AS

BEGIN TRY
	BEGIN TRANSACTION;
    -- Query
	UPDATE tblReceivingCard
	SET [Barcode] = @barcode, UpdatedBy = @userid
	--, UpdatedDate = GETDATE()
	WHERE ReceivingCardID = @id;
	-- Commit
    COMMIT TRANSACTION;

	Select * from tblReceivingCard where ReceivingCardID = @id 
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


Completion time: 2026-12-02T08:50:47.9475419+07:00
