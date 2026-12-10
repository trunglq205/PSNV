Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE PROCEDURE [dbo].[SearchDAInv] --SearchDAInv 0,'null,'','','4500294895','3','H1155CE73EU-P','400','0','false',1,10

--exec SearchDAInv 0,'','','','','','4500321248','4','ZK1SVN020H0065',2,'false',1,10 -- Tuấn Anh


--exec SearchDAInv null,'','','','','','','','F4024-3L10',78.0,'false',1,10


    @type TINYINT,
    @date NVARCHAR(10),
    @vendorcode NVARCHAR(20),
    @globalCode NVARCHAR(20),
    @daInvNo NVARCHAR(50),
    @daInvItem NVARCHAR(10),
    @poNo NVARCHAR(30),
    @poItem NVARCHAR(10),
    @material NVARCHAR(50),
    @quantity FLOAT,
    @includeGoodReceipt BIT,
    @pageNumber INT,
    @pageSize INT
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    DECLARE @StartRow INT;
    DECLARE @EndRow INT;
    SET @StartRow = (@PageNumber - 1) * @PageSize + 1;
    SET @EndRow = @StartRow + @PageSize - 1;

    CREATE TABLE #TempQuantityTable (
        Type BIGINT,
        DetailID BIGINT,
        QuantityI FLOAT,
        --PRIMARY KEY CLUSTERED (Type, DetailID,QuantityI)
    );

    CREATE TABLE #TempTable (
        [Type] TINYINT,
        [ID] BIGINT,
        [No] NVARCHAR(50),
        [LotNo] NVARCHAR(20),
        [VendorCode] NVARCHAR(50),
        [Status] TINYINT,
        [DAInvDate] DATETIME,
        [CreatedDate] DATETIME,
        [CreatedBy] NVARCHAR(10),
        [UpdatedDate] DATETIME,
        [UpdatedBy] NVARCHAR(10),
        [Quantity] FLOAT,

		-- Thêm logic kho NG
		[Sloc] nvarchar(10),
		[DAInvNo] nvarchar(50),
    );

    IF (@material IS NOT NULL)
    BEGIN
        IF (@PONO IS NULL OR @PONO = '') AND (@POItem IS NULL OR @POItem = '')
        BEGIN
            INSERT INTO #TempQuantityTable (Type, DetailID, QuantityI)
            SELECT 0, dd.DADetailID, dd.TotalQuantity
            FROM tblDADetail dd
            WHERE Material = @material			
            UNION ALL
            SELECT 1, id.InvoiceDetailID, id.TotalQuantity
            FROM tblInvoiceDetail id
            WHERE Material = @material			
        END
        ELSE
        BEGIN
            INSERT INTO #TempQuantityTable (Type, DetailID, QuantityI)
            SELECT 0, di.DADetailID, di.PlanQuantity
            FROM tblDAItemDetail di
            INNER JOIN tblDADetail dd ON dd.Material = @material AND dd.DADetailID = di.DADetailID 
            WHERE CAST(di.POItem AS INT) = CAST(@POItem AS INT)
              AND di.PONo = @PONO
              AND (di.DAItem LIKE '%' + @DAInvItem + '%' OR @DAInvItem = '')			  
            UNION ALL
            SELECT 1, ii.InvoiceDetailID, ii.PlanQuantity
            FROM tblInvoiceItemDetail ii
            INNER JOIN tblInvoiceDetail id ON id.Material = @material AND id.InvoiceDetailID = ii.InvoiceDetailID and ii.Status <> 1
            WHERE CAST(ii.POItem AS INT) = CAST(@POItem AS INT)
              AND ii.PONo = @PONO
              AND (ii.InvoiceItem LIKE '%' + @DAInvItem + '%' OR @DAInvItem = '')			  
        END
    END

    INSERT INTO #TempTable (Type, ID, No, LotNo, VendorCode, Status, DAInvDate, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, Quantity,Sloc,DAInvNo)
    SELECT DISTINCT 0 AS Type, da.DAID AS ID, da.DANo AS No, da.LotNo, da.VendorCode, da.STATUS, da.DADate, da.CreatedDate, da.CreatedBy, da.UpdatedDate, da.UpdatedBy, QtyTmp.QuantityI AS Quantity, dad.Sloc as Sloc, da.DANo as DAInvNo
    FROM tblDA da
    INNER JOIN tblDADetail dad ON da.DAID = dad.DAID
    INNER JOIN tblDAItemDetail did ON dad.DADetailID = did.DADetailID 
    LEFT JOIN #TempQuantityTable QtyTmp ON QtyTmp.DetailID = dad.DADetailID AND QtyTmp.Type = 0
    WHERE (dad.Material LIKE '%' + @material + '%' OR @material = '')
      AND dad.STATUS <> 1 
	 
      AND (CAST(did.DAItem AS INT) = CAST(@DAInvItem AS INT) OR @DAInvItem = '')
      AND (CAST(did.POItem AS INT) = CAST(@POItem AS INT) OR @POItem = '')
      AND (did.PONo LIKE '%' + @PONO + '%' OR @PONO = '')
      AND ((@includeGoodReceipt = 1 AND did.STATUS <> 1) OR did.STATUS = 0)
	  AND NOT EXISTS (SELECT * FROM tblMasterSloc mts WHERE mts.Sloc = dad.Sloc AND mts.Address = 'JPT')
	  AND ( 
	  --DANo like '240%' or 
	  DANo like '250%'  or  DANo like '260%'   or  DANo like '270%' )
	  --AND DAItemDetailID not in (SELECT ItemDetailID FROM [dbo].[tblTimeGRToSap] where Type=0 and DateTimeToSAP<=GETDATE())
	  AND DATEDIFF(DAY,da.CreatedDate,GETDATE()) < 20
    UNION ALL
    
    SELECT DISTINCT 1 AS Type, inv.InvoiceID AS ID, inv.InvoiceNo AS No, inv.LotNo, inv.VendorCode, inv.STATUS, inv.InvoiceDate, inv.CreatedDate, inv.CreatedBy, inv.UpdatedDate, inv.UpdatedBy, QtyTmp.QuantityI AS Quantity, ind.Sloc as Sloc, inv.InvoiceNo 
as DAInvNo
    FROM tblInvoice inv
    INNER JOIN tblInvoiceDetail ind ON inv.InvoiceID = ind.InvoiceID
    INNER JOIN tblInvoiceItemDetail iid ON ind.InvoiceDetailID = iid.InvoiceDetailID
    LEFT JOIN #TempQuantityTable QtyTmp ON QtyTmp.DetailID = ind.InvoiceDetailID AND QtyTmp.Type = 1
    WHERE (ind.Material LIKE '%' + @material + '%' OR @material = '')
      AND ind.STATUS <> 1
      AND (CAST(iid.InvoiceItem AS INT) = CAST(@DAInvItem AS INT) OR @DAInvItem = '')
      AND (CAST(iid.POItem AS INT) = CAST(@POItem AS INT) OR @POItem = '')
      AND (iid.PONo LIKE '%' + @PONO + '%' OR @PONO = '')
      AND ((@includeGoodReceipt = 1 AND iid.STATUS <> 1) OR iid.STATUS = 0)
	  --Tuấn Anh thêm
	  and ((iid.STATUS = 0 and @type = 21) or @type <> 21 or @type is null)
	  --
	  AND NOT EXISTS (SELECT * FROM tblMasterSloc mts WHERE mts.Sloc = ind.Sloc AND mts.Address = 'JPT')
	 --AND InvoiceItemDetailID not in (SELECT ItemDetailID FROM [dbo].[tblTimeGRToSap] where Type=1 and DateTimeToSAP<=GETDATE())


    DECLARE @totalRecords INT;



	if(@type = 13)

	begin
	SELECT @totalRecords = COUNT(*)
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1 ) and Sloc in ( SELECT Sloc FROM tblTypeFrequency where Category = 'NG')
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	  -- AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') =FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0;

    SELECT TEMP.[Type], TEMP.[ID], TEMP.[No], TEMP.[LotNo], TEMP.[VendorCode], TEMP.[Status], TEMP.[CreatedDate], TEMP.[CreatedBy], TEMP.[UpdatedDate], TEMP.[UpdatedBy], TEMP.[Quantity], @totalRecords AS TotalRecord
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1) and Sloc  in ( SELECT Sloc FROM tblTypeFrequency where Category = 'NG')
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	   --AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0
    ORDER BY TEMP.CreatedDate DESC
    OFFSET (@StartRow - 1) ROWS FETCH NEXT @PageSize ROWS ONLY;
	end

	else if (@type = 20)
	begin
		SELECT @totalRecords = COUNT(*)
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1 ) and DAInvNo like '%PMD Return%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	  -- AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') =FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0;

    SELECT TEMP.[Type], TEMP.[ID], TEMP.[No], TEMP.[LotNo], TEMP.[VendorCode], TEMP.[Status], TEMP.[CreatedDate], TEMP.[CreatedBy], TEMP.[UpdatedDate], TEMP.[UpdatedBy], TEMP.[Quantity], @totalRecords AS TotalRecord
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1) and DAInvNo like '%PMD Return%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	   --AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0
    ORDER BY TEMP.CreatedDate DESC
    OFFSET (@StartRow - 1) ROWS FETCH NEXT @PageSize ROWS ONLY;
	end

	else if (@type = 21)
	begin
	SELECT @totalRecords = COUNT(*)
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1 ) and DAInvNo like '%PMD Recycle%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	  -- AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') =FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0;

    SELECT TEMP.[Type], TEMP.[ID], TEMP.[No], TEMP.[LotNo], TEMP.[VendorCode], TEMP.[Status], TEMP.[CreatedDate], TEMP.[CreatedBy], TEMP.[UpdatedDate], TEMP.[UpdatedBy], TEMP.[Quantity], @totalRecords AS TotalRecord
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = 1) and DAInvNo like '%PMD Recycle%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	   --AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0
    ORDER BY TEMP.CreatedDate DESC
    OFFSET (@StartRow - 1) ROWS FETCH NEXT @PageSize ROWS ONLY;
	end

	else
	begin
	SELECT @totalRecords = COUNT(*)
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = @type OR @type IS NULL) and Sloc not in ( SELECT Sloc FROM tblTypeFrequency where Category = 'NG') and DAInvNo not like '%PMD%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	  -- AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') =FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0;

    SELECT TEMP.[Type], TEMP.[ID], TEMP.[No], TEMP.[LotNo], TEMP.[VendorCode], TEMP.[Status], TEMP.[CreatedDate], TEMP.[CreatedBy], TEMP.[UpdatedDate], TEMP.[UpdatedBy], TEMP.[Quantity], @totalRecords AS TotalRecord
    FROM #TempTable AS TEMP
    INNER JOIN tblVendor vd ON TEMP.VendorCode = vd.VendorCode
    WHERE vd.STATUS <> 1
      AND (vd.VendorCode LIKE '%' + @vendorcode + '%' OR @vendorcode = '')
      AND (vd.GlobalCode LIKE '%' + @GlobalCode + '%' OR @GlobalCode = '')
      AND (TEMP.Type = @type OR @type IS NULL) and Sloc not in ( SELECT Sloc FROM tblTypeFrequency where Category = 'NG') and DAInvNo not like '%PMD%'
      AND (TEMP.No LIKE '%' + @daInvNo + '%' OR @daInvNo = '')
      AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = @date OR @date = '')
	   --AND (FORMAT(TEMP.DAInvDate, 'yyyy-MM-dd') = FORMAT(GETDATE(), 'yyyy-MM-dd'))
      AND (TEMP.Quantity >= @quantity OR @quantity IS NULL)
      AND TEMP.STATUS = 0
    ORDER BY TEMP.CreatedDate DESC
    OFFSET (@StartRow - 1) ROWS FETCH NEXT @PageSize ROWS ONLY;
	end

   

	--minh test
    --DROP TABLE #TempQuantityTable;
    --DROP TABLE #TempTable;
END;





Completion time: 2026-12-10T15:47:53.7644671+07:00
