Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE PROCEDURE [dbo].[Update_Quantity_DA_INVOCIE_Item_Detail]
    @rcid BIGINT,
    @jsondata NVARCHAR(MAX),
    @userid NVARCHAR(10),
    @isPoPending BIT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @idDaItem BIGINT;
        DECLARE @type BIT;
        DECLARE @qty FLOAT;
		-- TA Thêm 14012026
		Declare @InvoiceNoCheck nvarchar(50)
		Declare @InvoiceIDCheck bigint
		Declare @InvoiceItemDetailIDCheck bigint
		Declare @InvoiceDetailIDCheck bigint

        SELECT TOP 1
            @idDaItem = DAInvDetailId,
            @type = ReceivingType,
            @qty = CurrentQuantity
        FROM tblReceivingCard
        WHERE ReceivingCardID = @rcid;

        IF @type = 0 AND (SELECT COUNT(*) FROM tblDAItemDetail WHERE DADetailID = @idDaItem) = 1
        BEGIN
            UPDATE tblDAItemDetail
            SET ActualQuantity = CASE WHEN ActualQuantity - @qty < 0 THEN 0 ELSE ActualQuantity - @qty END,
                STATUS = 0,
                Noted = CONCAT('UpdatedBy=', @userid),
                DateNoted = GETDATE()
            WHERE DADetailID = @idDaItem;

            UPDATE tblReceivingCard SET Status = 1 WHERE ReceivingCardID = @rcid;
            UPDATE tblBlockReceivingCard SET Status = 1 WHERE ReceivingCardID = @rcid;
            UPDATE tblReceivingCardDetail SET Status = 1 WHERE ReceivingCardID = @rcid;

            SELECT * FROM tblDAItemDetail WHERE DADetailID = @idDaItem;
        END
        ELSE IF @type = 1 AND (SELECT COUNT(*) FROM tblInvoiceItemDetail WHERE InvoiceDetailID = @idDaItem) = 1
        BEGIN

		

            UPDATE tblInvoiceItemDetail
            SET ActualQuantity = CASE WHEN ActualQuantity - @qty < 0 THEN 0 ELSE ActualQuantity - @qty END,
                STATUS = 0,
                Noted = CONCAT('UpdatedBy=', @userid),
                DateNoted = GETDATE()
            WHERE InvoiceDetailID = @idDaItem;

            UPDATE tblReceivingCard SET Status = 1 WHERE ReceivingCardID = @rcid;
            UPDATE tblBlockReceivingCard SET Status = 1 WHERE ReceivingCardID = @rcid;
            UPDATE tblReceivingCardDetail SET Status = 1 WHERE ReceivingCardID = @rcid;

            SELECT * FROM tblInvoiceItemDetail WHERE InvoiceDetailID = @idDaItem;
        END
        ELSE
        BEGIN
            DECLARE @Data TABLE (
                Id BIGINT,
                Quantity FLOAT,
                STATUS TINYINT,
                Type TINYINT,
                Barcode NVARCHAR(4000)
            );

            INSERT INTO @Data (Id, Quantity, STATUS, Type, Barcode)
            SELECT
                jsonValues.Id,
                jsonValues.Quantity,
                jsonValues.STATUS,
                jsonValues.Type,
                jsonValues.Barcode
            FROM OPENJSON(@jsondata)
            WITH (
                Id BIGINT '$.Id',
                Quantity FLOAT '$.Quantity',
                STATUS TINYINT '$.Status',
                Type TINYINT '$.Type',
                Barcode NVARCHAR(4000) '$.Barcode'
            ) AS jsonValues;

            IF EXISTS (SELECT 1 FROM @Data WHERE Type = 0)
            BEGIN
                IF (@isPoPending = 1)
                BEGIN
                    UPDATE target
                    SET ActualQuantity = CASE WHEN ActualQuantity - ISNULL(source.TotalQuantity, 0) < 0 THEN 0 ELSE ActualQuantity - ISNULL(source.TotalQuantity, 0) END,
                        STATUS = 0
                    FROM tblDAItemDetail AS target
                    INNER JOIN (
                        SELECT DAInvoiceItemDetailID, SUM(CurrentQuantity) AS TotalQuantity
                        FROM tblReceivingCardDetail
                        WHERE ReceivingCardID = @rcid
                        GROUP BY DAInvoiceItemDetailID
                    ) AS source ON target.DAItemDetailID = source.DAInvoiceItemDetailID
                    WHERE target.STATUS <> 3;

               UPDATE tblDAItemDetail
                    SET Status = 2,
                        Noted = CONCAT('AutoSetStatus2_', @userid),
                        DateNoted = GETDATE()
                    WHERE PlanQuantity = ActualQuantity AND Status <> 3;

                    SELECT u.*
                    FROM tblDAItemDetail AS u
                    INNER JOIN tblReceivingCardDetail AS d ON u.DAItemDetailID = d.DAInvoiceItemDetailID;
                END
                ELSE
                BEGIN
                    UPDATE d
                    SET STATUS = p.STATUS,
                        ActualQuantity = p.Quantity,
                        UpdatedDate = GETDATE(),
                        UpdatedBy = @userid,
                        Noted = CONCAT('ManualSet_', @userid),
                        DateNoted = GETDATE()
                    FROM tblDAItemDetail d
                    INNER JOIN @Data p ON d.DAItemDetailID = p.Id AND d.STATUS <> 1;

                    UPDATE tblDAItemDetail
                    SET Status = 2,
                        Noted = CONCAT('AutoStatus2_', @userid),
                        DateNoted = GETDATE()
                    WHERE PlanQuantity = ActualQuantity AND Status <> 3;

                    SELECT u.*
                    FROM tblDAItemDetail AS u
                    INNER JOIN @Data AS d ON u.DAItemDetailID = d.Id;
                END
            END
            ELSE
            BEGIN
                IF @isPoPending = 1
                BEGIN
                    UPDATE target
                    SET ActualQuantity = CASE WHEN ActualQuantity - ISNULL(source.TotalQuantity, 0) < 0 THEN 0 ELSE ActualQuantity - ISNULL(source.TotalQuantity, 0) END,
                        STATUS = 0
                    FROM tblInvoiceItemDetail AS target
                    INNER JOIN (
                        SELECT DAInvoiceItemDetailID, SUM(CurrentQuantity) AS TotalQuantity
                        FROM tblReceivingCardDetail
                        WHERE ReceivingCardID = @rcid
                        GROUP BY DAInvoiceItemDetailID
                    ) AS source ON target.InvoiceItemDetailID = source.DAInvoiceItemDetailID
                    WHERE target.STATUS <> 3;

                    UPDATE tblInvoiceItemDetail
                    SET Status = 2,
                        Noted = CONCAT('AutoInvStatus2_', @userid),
                        DateNoted = GETDATE()
                    WHERE PlanQuantity = ActualQuantity AND Status <> 3;

                    SELECT u.*
                    FROM tblInvoiceItemDetail AS u
                    INNER JOIN tblReceivingCardDetail AS d ON u.InvoiceItemDetailID = d.DAInvoiceItemDetailID;
                END
                ELSE
                BEGIN
                  
				    --UPDATE d
        --            SET STATUS = p.STATUS,
        --                ActualQuantity = p.Quantity,
        --                UpdatedDate = GETDATE(),
        --                UpdatedBy = @userid,
        --                Noted = CONCAT('ManualInv_', @userid),
        --                DateNoted = GETDATE()
        --            FROM tblInvoiceItemDetail d
        --            INNER JOIN @Data p ON d.InvoiceItemDetailID = p.Id AND d.STATUS <> 1;



					-- Thêm 
		
						Select top 1 @InvoiceItemDetailIDCheck = Id from @Data

					    select top 1   @InvoiceDetailIDCheck = InvoiceDetailID from tblInvoiceItemDetail where InvoiceItemDetailID = @InvoiceItemDetailIDCheck

						Select @InvoiceIDCheck = InvoiceID, @InvoiceNoCheck = InvoiceNo  from tblInvoice where InvoiceID in (Select top 1 InvoiceID from tblInvoiceDetail where InvoiceDetailID = @InvoiceDetailIDCheck)

						if(@InvoiceNoCheck like '%PMD Recycle%' or @InvoiceNoCheck like '%PMD Return%')
							begin
								Update tblInvoiceDetail set TrackingNumber = '888888', TrackingNumberUpdatedBy = 'PMD', TrackingNumberUpdatedDate = getdate() where InvoiceDetailID = @InvoiceDetailIDCheck


							end

						--if(@InvoiceNoCheck like '%PMD Recycle%')
						--begin
						-- UPDATE d
						--SET STATUS = 2,
      --                  ActualQuantity = p.Quantity,
      --                  UpdatedDate = GETDATE(),
      --                  UpdatedBy = @userid,
      --                  Noted = CONCAT('ManualInv_', @userid),
      --                  DateNoted = GETDATE()
      --              FROM tblInvoiceItemDetail d
      --              INNER JOIN @Data p ON d.InvoiceItemDetailID = p.Id AND d.STATUS <> 1;
						--end
						--else
						--begin
						-- UPDATE d
      --              SET STATUS = p.STATUS,
      --                  ActualQuantity = p.Quantity,
      --                  UpdatedDate = GETDATE(),
      --                  UpdatedBy = @userid,
      --                  Noted = CONCAT('ManualInv_', @userid),
      --                  DateNoted = GETDATE()
      --              FROM tblInvoiceItemDetail d
      --              INNER JOIN @Data p ON d.InvoiceItemDetailID = p.Id AND d.STATUS <> 1;
						--end

					UPDATE d
                    SET STATUS = p.STATUS,
                        ActualQuantity = p.Quantity,
                        UpdatedDate = GETDATE(),
                        UpdatedBy = @userid,
                        Noted = CONCAT('ManualInv_', @userid),
                        DateNoted = GETDATE()
                    FROM tblInvoiceItemDetail d
                    INNER JOIN @Data p ON d.InvoiceItemDetailID = p.Id AND d.STATUS <> 1;


					-- kêt thúc Thêm


                    UPDATE tblInvoiceItemDetail
                    SET Status = 2,
                        Noted = CONCAT('AutoMatchInv_', @userid),
                        DateNoted = GETDATE()
                    WHERE PlanQuantity = ActualQuantity AND Status <> 3;

                    SELECT u.*
                    FROM tblInvoiceItemDetail AS u
                    INNER JOIN @Data AS d ON u.InvoiceItemDetailID = d.Id;
                END
            END
        END

        -- Cập nhật bảng POPending nếu là PO
        UPDATE t1
        SET GRQuantity = GRQuantity - detail.CurrentQuantity,
            SUB = SUB + detail.CurrentQuantity
        FROM tblPOPending t1
        INNER JOIN tblReceivingCardDetail detail ON detail.ReceivingCardID = @rcid AND detail.IsPOPending = 1
        WHERE t1.BarcodeRCDetail = detail.Barcode;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR (@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END


Completion time: 2026-12-16T14:57:18.4685842+07:00
