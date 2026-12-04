Nguon DAItemDetailID       DADetailID           DAItem     PONo                           PlanQuantity           ActualQuantity         Status CreatedDate             CreatedBy  UpdatedDate             UpdatedBy  POItem     DeliveryDate NOTED                                              DATENOTED
----- -------------------- -------------------- ---------- ------------------------------ ---------------------- ---------------------- ------ ----------------------- ---------- ----------------------- ---------- ---------- ------------ -------------------------------------------------- -----------------------

(0 rows affected)

Nguon   InvoiceItemDetailID  InvoiceDetailID      InvoiceItem PONo                           POItem     PlanQuantity           ActualQuantity         Status CreatedDate             CreatedBy  UpdatedDate             UpdatedBy  NOTED                                              DATENOTED
------- -------------------- -------------------- ----------- ------------------------------ ---------- ---------------------- ---------------------- ------ ----------------------- ---------- ----------------------- ---------- -------------------------------------------------- -----------------------
Invoice 357436               250807               000144      4500319632                     00019      9000                   6000                   0      2026-12-03 06:38:22.920 2009109    2026-12-04 13:29:35.977 2006687    ManualInv_2006687                                  2026-12-04 13:29:35.977

(1 row affected)

TABLE_NAME                                                                                                                       COLUMN_NAME
-------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------------------------------------------------------
DM_FreeLocation                                                                                                                  PONo
tblBarcodeNG                                                                                                                     POItem
tblBarcodeNG                                                                                                                     PONo
tblDAItemDetail                                                                                                                  POItem
tblDAItemDetail                                                                                                                  PONo
tblDataDAErrorToSAP                                                                                                              POItem
tblDataDAErrorToSAP                                                                                                              PONo
tblDataInvoiceErrorToSAP                                                                                                         POItem
tblDataInvoiceErrorToSAP                                                                                                         PONo
tblInvoiceItemDetail                                                                                                             POItem
tblInvoiceItemDetail                                                                                                             PONo
tblPOPending                                                                                                                     PONo
View_DM_FreeLocation                                                                                                             PONo

(13 rows affected)


Completion time: 2026-12-04T16:54:09.2999005+07:00
