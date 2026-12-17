  
CREATE PROCEDURE [dbo].[SearchSMTPanacimFromRC]  
  @type tinyint  
 ,@material nvarchar(50)  
 ,@vendorcode nvarchar(10)  
 ,@plant nvarchar(10)  
 ,@sloc nvarchar(10)  
 ,@ReceivingCardDate date  
    ,@PageNumber INT = 1 -- Giá trị mặc định là 1  
    ,@PageSize INT = 0  -- Giá trị mặc định là 0, giả sử 0 là lấy tất cả  
AS  
BEGIN  
 SET NOCOUNT ON;  
  
    DECLARE @StartRow INT;  
    -- Tính toán chỉ số bắt đầu của các bản ghi cần lấy  
    SET @StartRow = (@PageNumber - 1) * @PageSize + 1;  
 DECLARE @TotalRecord INT;  
  
 CREATE TABLE #PanacimTemp (  
  sReelID nvarchar(50) ,  
  dCreated datetime ,  
  sBarcodeID nvarchar(50) ,  
  PstgDate date ,  
  dCreatedReel datetime ,  
  )  
  
 INSERT INTO #PanacimTemp (  
  sReelID  
  ,dCreated  
  ,sBarcodeID  
  ,PstgDate  
  ,dCreatedReel  
  )  
 SELECT DISTINCT de.sReelID  
  ,de.dCreated  
  ,de.sBarcodeID  
  ,de.PstgDate  
  ,rt.dCreated  
 FROM tblDefine_SMT de inner join tblReceivingCard rc   
 ON de.sBarcodeID = rc.ReceivingCardID AND rc.Status <> 1  
 LEFT JOIN tblReelTransaction rt ON de.sReelID = rt.sReelID  
 WHERE de.iStatus <> 99  
  
 SET @TotalRecord = (  
   SELECT COUNT(*) AS TotalRecord  
   FROM tblReceivingCard rc  
   WHERE (rc.Sloc like '%210' OR Sloc = '52S0' or Sloc ='92S0' )  AND (rc.Sloc  LIKE '%' + @sloc + '%' or @sloc = '') AND (rc.Material  LIKE '%' + TRIM(@material) + '%' or @material = '')  
    AND (rc.ReceivingType = @type OR @type is null)   
    AND (rc.VendorCode LIKE '%' + @vendorcode + '%' or @vendorcode = '')  
    AND (rc.Plant LIKE '%' + @plant + '%' or @plant = '')  AND (@ReceivingCardDate = rc.ReceivingCardDate or @ReceivingCardDate is null)  
    AND rc.Status <> 1);  
  
  
  SELECT Distinct rc.ReceivingCardID,  
     rc.ReceivingType,  
     rc.ReceivingCardTime,  
     rc.Reason,  
     rc.Plant,  
     rc.ReceivingCardDate,  
     rc.Urgent,  
     rc.ULCOC,  
     rc.Material,  
     rc.MaterialType,  
     rc.MaterialFrequency,  
     rc.Sloc,  
     rc.CodeDate,  
     rc.TotalQuantity,  
     rc.CurrentQuantity,  
     rc.SamplingCheck,  
     rc.BoxQuantity,  
     rc.RohsCheck,  
     rc.DAInvNo,  
     rc.VendorCode,  
     rc.VendorName,  
     rc.PL,  
     rc.Rohs,  
     rc.Barcode,  
     rc.Status,  
     rc.CreatedDate,  
     rc.CreatedBy,  
     rc.UpdatedDate,  
     rc.UpdatedBy,  
     rc.HaveBarcode,  
     rc.TemporaryAreaCode,  
     rc.DAInvId,  
     rc.DAInvDetailId,  
     rc.PlanOrderNumber,  
     rc.Category,  
     rc.QtyDAInv,  
     (SELECT TOP 1 pn.dCreated FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) AS PrintPanacimDate,  
     CASE   
    WHEN (SELECT COUNT(distinct pn.sReelID) FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) > 0   
     THEN CAST(1 AS BIT)   
     ELSE CAST(0 AS BIT)   
     END AS IsPrintPanacim,  
     (SELECT TOP 1 pn.dCreatedReel FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) AS PrintCheckPanacim,  
     CASE   
    WHEN (SELECT COUNT(distinct pn.sReelID) FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) > 0   
     THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT)   
     END AS CheckPanacim,  
     CASE   
    WHEN (SELECT COUNT(*) FROM tblNoPrintPanacim npr WHERE TRIM(npr.Material) = TRIM(rc.Material) AND TRIM(npr.Sloc) = TRIM(rc.Sloc) AND TRIM(npr.Plant) = TRIM(rc.Plant)) > 0   
     THEN CAST(1 AS BIT)   
     ELSE CAST(0 AS BIT)   
     END AS IsNoPrintPanacim,  
     CASE   
    WHEN ((SELECT COUNT(pn.dCreated) FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) = (SELECT COUNT( pn.dCreatedReel) FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) AND ((SELECT TOP 1 pn.dCreated FROM #PanacimTemp pn WHERE 
pn.sBarcodeID = rc.ReceivingCardID)) is not null)   
     THEN CAST(0 AS BIT)   
     ELSE CAST(1 AS BIT)   
     END  AS IsChecking,  
   (SELECT COUNT(pn.dCreated) FROM #PanacimTemp pn WHERE pn.sBarcodeID = rc.ReceivingCardID) AS TotalReel  
   ,@TotalRecord as TotalRecord  
  FROM tblReceivingCard rc  
  WHERE (rc.Sloc like '%210' OR Sloc = '52S0' or Sloc ='92S0' ) AND (rc.Sloc  LIKE '%' + @sloc + '%' or @sloc = '') AND (rc.Material  LIKE '%' + TRIM(@material) + '%' or @material = '')  
   AND (rc.ReceivingType = @type OR @type is null)   
   AND (rc.VendorCode LIKE '%' + @vendorcode + '%' or @vendorcode = '')  
   AND (rc.Plant LIKE '%' + @plant + '%' or @plant = '')  AND (@ReceivingCardDate = rc.ReceivingCardDate or @ReceivingCardDate is null)  
   AND rc.Status <> 1  
  
        ORDER BY rc.ReceivingCardID DESC  
        OFFSET (@StartRow - 1) ROWS FETCH NEXT @PageSize ROWS ONLY;  
END
