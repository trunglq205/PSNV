ObjName                                                                                                                          DoanCode
-------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
DeleteInvoiceNotYetGR                                                                                                            UPDATE tblInvoiceDetail
	SET TotalQuantity = TotalQuantity - (
			SELECT sum(PlanQuantity)
			FROM @tempInvoiceItemDetail TEMP
			WHERE TEMP.InvoiceDetailId = InvoiceDetailId
			GROUP BY TEMP.InvoiceDetailId
			)
		, UpdatedBy = @uuid
		,UpdatedDat
DeleteMultipleInvoice                                                                                                            UPDATE tblInvoiceDetail
	SET TotalQuantity = TotalQuantity - (
			SELECT sum(PlanQuantity)
			FROM @tempInvoiceItemDetail TEMP
			WHERE TEMP.InvoiceDetailId = InvoiceDetailId
			GROUP BY TEMP.InvoiceDetailId
			)
		, UpdatedBy = @uuid
		,UpdatedDat
INVOICE_DETAIL_ITEM_Add                                                                                                          UPDATE tblInvoiceDetail
	SET TotalQuantity = ISNULL((
				SELECT SUM(d.PlanQuantity)
				FROM tblInvoiceItemDetail d
				WHERE d.InvoiceDetailID = @InvoiceDetailID
				), 0)
	WHERE InvoiceDetailID = @InvoiceDetailID;

	SELECT (
			ISNULL((SELECT T
Update_Quantity_DA_INVOCIE_Item_Detail                                                                                           Update tblInvoiceDetail set TrackingNumber = '888888', TrackingNumberUpdatedBy = 'PMD', TrackingNumberUpdatedDate = getdate() where InvoiceDetailID = @InvoiceDetailIDCheck


							end

						--if(@InvoiceNoCheck like '%PMD Recycle%')
						--begin
UpdateInvoiceDetailTrackingNumber                                                                                                UPDATE tblInvoiceDetail
	SET TrackingNumber = @trackingnumber
	OUTPUT INSERTED.InvoiceDetailID
	WHERE InvoiceDetailID = @id AND Status <> 1;
	-- Commit
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
	IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION


UpdateStatusInvoiceToSapAlready                                                                                                  UPDATE tblInvoiceDetail 
	SET Status = 3 
	WHERE InvoiceID = @invoiceid

	UPDATE tblInvoiceItemDetail
	SET Status = 3 
	WHERE InvoiceDetailID IN (SELECT InvoiceDetailID 
							  FROM tblInvoiceDetail(NOLOCK)
							  WHERE InvoiceID = @invoiceid)



Completion time: 2026-12-16T14:59:18.8939694+07:00
