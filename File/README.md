---hung.ledinh
ALTER PROCEDURE [dbo].[GetKittingListDetailsNew] 
--GetKittingListDetailsNew '2006166',null,'','','PNPG5500000ZA',null,null,null,1,0,'','','','','2026-04-16','0',null,0,'',0,1,200,null
	@userid AS NVARCHAR(50)
	,@KittingListID BIGINT
	,@barcode NVARCHAR(4000)
	,@kittingTimeType NVARCHAR(5)
	,@material NVARCHAR(50)
	,@startTime INT
	,@endTime INT
	,@isOnTheHour BIT
	,@isJIT BIT
	,@isKittingEnough BIT
	,@model NVARCHAR(50)
	,@category NVARCHAR(50)
	,@reason NVARCHAR(50)
	,@uploadno NVARCHAR(20)
	,@deliverydate NVARCHAR(50)
	,@KittingType NVARCHAR(5)
	,@isUrgent BIT
	,@isDay BIT
	,@LocationName nvarchar(50)
	,@isDownstairs BIT
	,@PageNumber INT = 1 -- Giá trị mặc định là 1
	,@PageSize INT = 0 -- Giá trị mặc định là 0, giả sử 0 là lấy tất cả
	,@line nvarchar(100) = null
AS
--BEGIN
--	DECLARE @CountQtyKitting INT;
--	DECLARE @StartRow INT;
--        -- Tính toán chỉ số bắt đầu của các bản ghi cần lấy
--        SET @StartRow = (@PageNumber - 1) * @PageSize + 1;

--		SELECT 
--		t.PositionName
--		,t.PIC
--		,t.Material
--		,t.Plant
--		,t.Sloc
--		,t.ReceivingCardDate
--		,t.ReceivingCardTime
--		,t.CurrentQuantity
--		,t.TotalQuantity
--		,t.Unit
--		--,t.RowNum
--		INTO #TempDataLocationFIFO
--		FROM (
--		  SELECT 
--		  --top 1
--		  b.Name AS 'PositionName'
--				,r.PIC
--				,rc.ReceivingCardDate
--				,rc.ReceivingCardTime
--				,rc.CurrentQuantity
--				,rc.TotalQuantity
--				,rc.Material
--				,rc.Plant
--				,rc.Sloc
--				,b.Unit
--				--,ROW_NUMBER() OVER (PARTITION BY rc.Material, rc.Plant, rc.Sloc ORDER BY rc.ReceivingCardDate ASC) AS RowNum
--			FROM tblReceivingCard (nolock) rc 
--			INNER JOIN tblBlockReceivingCard (nolock)  brc ON rc.ReceivingCardID = brc.ReceivingCardID AND rc.STATUS = 0 AND brc.STATUS = 0 AND rc.CurrentQuantity <> 0
--			INNER JOIN tblBlock (nolock)  b ON brc.BlockID = b.BlockID AND b.STATUS = 0
--			INNER JOIN tblRack (nolock)  r ON b.RackID = r.RackID AND r.STATUS = 0
--			--- only find 1 rc to kitting
--			--where rc.Material= 
--			--Order by rc.ReceivingCardDate asc
--			) AS t
--		ORDER BY t.ReceivingCardDate ASC, Unit ASC

--		create table #TempStorageLastLot (
--		ReceivingCardID bigint,
--		PositionName nvarchar(50),
--		PIC nvarchar(50),
--		Material nvarchar(50),
--		Plant nvarchar(50),
--		Sloc nvarchar(50),
--		CreatedDate datetime)
--		 CREATE NONCLUSTERED INDEX IX_TempStorageLastLot_Material_Sloc_Plant_CreatedDate
--        ON #TempStorageLastLot (Material, Sloc, Plant, CreatedDate DESC);
--		insert INTO #TempStorageLastLot(
--		ReceivingCardID ,
--		PositionName ,
--		PIC ,
--		Material ,
--		Plant ,
--		Sloc ,
--		CreatedDate)
--		select
--		rc.ReceivingCardID,b.Name,r.PIC,rc.Material,rc.Plant,rc.Sloc,brc.CreatedDate
--		FROM 
--			tblReceivingCard (nolock)  rc
--			INNER JOIN tblBlockReceivingCard (nolock)  brc ON rc.ReceivingCardID = brc.ReceivingCardID AND brc.STATUS = 1
--			INNER JOIN tblBlock (nolock)  b ON brc.BlockID = b.BlockID AND b.STATUS = 0
--			INNER JOIN tblRack (nolock)  r ON b.RackID = r.RackID AND r.STATUS = 0;     

--    ;WITH KittingCTE AS (
--        SELECT DISTINCT
--            d.ID,
--            d.KittingListID,
--            d.Material,
--            d.Quantity,
--            d.Unit,
--            d.Sloc,
--            d.Descriptions,
--            d.PickedQuantity,
--			COALESCE(NULLIF(d.LocationName, ''),ISNULL(rc.PositionName,
--			(select top 1 PositionName FROM 
--			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  order by tep.CreatedDate desc))) AS LocationName,
--            COALESCE(NULLIF(d.PicUser, ''),
--			(select top 1 tep.PIC FROM 
--			#TempDataLocationFIFO tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  ORDER BY tep.ReceivingCardDate ASC, tep.Unit ASC, CASE WHEN tep.CurrentQuantity < tep.TotalQuantity THEN 0 ELSE 1 END),
--			(select top 1 PIC FROM 
--			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant   order by tep.CreatedDate desc)) AS PicUser,
--            d.Barcode,
--            d.KittingStatus,
--			d.MaterialReplace,
--			d.QuantityReplace,
--            d.SupplyStatus,
--			d.IsUrgent,
--            p.KittingTimeType,
--            p.KittingType,
--            p.Model,
--            p.TIME,
--            d.Line,
--            fre.Frequency,
--            CASE 
--                WHEN CHARINDEX('PL', q.IQCPL) > 0 
--                    OR CHARINDEX('A1', q.IQCPL) > 0 
--                    OR CHARINDEX('A2', q.IQCPL) > 0 
--                THEN 'PL'
--                ELSE ''
--            END AS PL,
--            p.Plant,
--            p.Category,
--            d.Descriptions AS Reason,
--            d.PullID AS UploadNo,
--            d.ReservationNo,
--            p.Deliverydate
--			,rc.ReceivingCardDate
--			,rc.ReceivingCardTime
--			,rc.CurrentQuantity
--			,rc.TotalQuantity
--			,rc.Unit AS UnitRc
--        FROM [dbo].[tblKittingListDetail] (nolock)  d
--        INNER JOIN tblKittingList (nolock)  p ON (
--         (@isDay = 0 AND p.Deliverydate >= CONVERT(DATE,@deliverydate) OR @deliverydate = '') OR ( @isDay = 1 AND p.Deliverydate = CONVERT(DATE,@deliverydate) OR @deliverydate = '')
--        )
--        AND (
--            (@startTime IS NULL AND @endTime IS NULL)
--            OR (
--                DATEPART(HOUR, p.TIME) >= @startTime
--                AND DATEPART(HOUR, p.TIME) <= @endTime
--                AND p.TIME IS NOT NULL
--            )
--        )
--        AND (
--            @isOnTheHour IS NULL
--            OR (
--                (@isOnTheHour = 1 AND DATEPART(HOUR, p.TIME) IN (@startTime, @endTime)
--                    AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) = '00')
--                OR (@isOnTheHour = 0 AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) <> '00')
--            )
--            AND p.TIME IS NOT NULL
--        )
--        AND (
--            @kittingTimeType = '' OR p.KittingTimeType = @kittingTimeType
--        )
--        AND d.KittingListID = p.ID
--        AND (
--            @KittingListID IS NULL OR @KittingListID = p.ID
--        )
--        AND (
--            p.KittingType = @KittingType OR @KittingType IS NULL
--        )
--        AND (
--            p.Category LIKE '%' + @category + '%' OR @category = ''
--        )
--		LEFT JOIN #TempDataLocationFIFO rc ON rc.Material = d.Material AND rc.Plant = p.Plant AND rc.Sloc = d.Sloc --AND rc.RowNum = 1
--        INNER JOIN tblTypeFrequency (nolock)  fre ON p.Plant = fre.Plant
--            AND d.Material = fre.Material AND d.Sloc = fre.Sloc
--            AND (
--                @isJIT IS NULL
--                OR (@isJIT = 1 AND fre.Frequency = 'JIT')
--                OR (@isJIT = 0 AND fre.Frequency <> 'JIT')
--            )
--        LEFT JOIN tblQM (nolock) q ON p.Plant = q.Plant AND d.Material = q.Material AND (CHARINDEX('PL', q.IQCPL) > 0 
--                 OR CHARINDEX('A1', q.IQCPL) > 0 
--                 OR CHARINDEX('A2', q.IQCPL) > 0)
--		WHERE  d.STATUS <> 1  
		
--		--UNION ALL

--		--SELECT DISTINCT
--  --          d.ID,
--  --          d.KittingListID,
--  --          d.MaterialReplace AS Material,
--  --          d.QuantityReplace AS Quantity,
--  --          d.Unit,
--  --          d.Sloc,
--  --          d.Descriptions,
--  --          d.PickedQuantity,
--		--	COALESCE(NULLIF(d.LocationName, ''),ISNULL(rc.PositionName,(select top 1 PositionName FROM 
--		--	#TempStorageLastLot dtep where dtep.Material = d.MaterialReplace AND dtep.Sloc = d.Sloc AND dtep.Plant = p.Plant  order by dtep.CreatedDate desc))) AS LocationName,
--  --          COALESCE(NULLIF(d.PicUser, ''),
--		--	(select top 1 tep.PIC FROM 
--		--	#TempDataLocationFIFO tep where tep.Material = d.MaterialReplace AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  ORDER BY tep.ReceivingCardDate ASC, tep.Unit ASC, CASE WHEN tep.CurrentQuantity < tep.TotalQuantity THEN 0 ELSE 1 END),
--		--	(select top 1 PIC FROM 
--		--	#TempStorageLastLot dtep where dtep.Material = d.MaterialReplace AND dtep.Sloc = d.Sloc AND dtep.Plant = p.Plant  order by dtep.CreatedDate desc)) AS PicUser,
--  --          d.Barcode,
--  --          d.KittingStatus,
--		--	d.MaterialReplace,
--		--	d.QuantityReplace,
--  --          d.SupplyStatus,
--		--	d.IsUrgent,
--  --          p.KittingTimeType,
--  --          p.KittingType,
--  --          p.Model,
--  --          p.TIME,
--  --          d.Line,
--  --          fre.Frequency,
--  --          CASE 
--  --              WHEN CHARINDEX('PL', q.IQCPL) > 0 
--  --                  OR CHARINDEX('A1', q.IQCPL) > 0 
--  --                  OR CHARINDEX('A2', q.IQCPL) > 0 
--  --              THEN 'PL'
--  --              ELSE ''
--  --          END AS PL,
--  --          p.Plant,
--  --          p.Category,
--  --          d.Descriptions AS Reason,
--  --          d.PullID AS UploadNo,
--  --          d.ReservationNo,
--  --          p.Deliverydate
--		--	,rc.ReceivingCardDate
--		--	,rc.ReceivingCardTime
--		--	,rc.CurrentQuantity
--		--	,rc.TotalQuantity
--		--	,rc.Unit AS UnitRc
--  --      FROM [dbo].[tblKittingListDetail]  d
--  --      INNER JOIN tblKittingList  p ON (
--  --         ( @isDay = 0 AND p.Deliverydate >= CONVERT(DATE,@deliverydate) OR @deliverydate = '') OR ( @isDay = 1 AND p.Deliverydate = CONVERT(DATE,@deliverydate) OR @deliverydate = '')
--  --      )
--  --      AND (
--  --          (@startTime IS NULL AND @endTime IS NULL)
--  --          OR (
--  --              DATEPART(HOUR, p.TIME) >= @startTime
--  --              AND DATEPART(HOUR, p.TIME) <= @endTime
--  --              AND p.TIME IS NOT NULL
--  --          )
--  --      )
--  --      AND (
--  --          @isOnTheHour IS NULL
--  --          OR (
--  --              (@isOnTheHour = 1 AND DATEPART(HOUR, p.TIME) IN (@startTime, @endTime)
--  --                  AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) = '00')
--  --              OR (@isOnTheHour = 0 AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) <> '00')
--  --          )
--  --          AND p.TIME IS NOT NULL
--  --      )
--  --      AND (
--  --          @kittingTimeType = '' OR p.KittingTimeType = @kittingTimeType
--  --      )
--  --      AND d.KittingListID = p.ID
--  --      AND (
--  --          @KittingListID IS NULL OR @KittingListID = p.ID
--  --      )
--  --      AND (
--  --          p.KittingType = @KittingType OR @KittingType IS NULL
--  --      )
--  --      AND (
--  --          p.Category LIKE '%' + @category + '%' OR @category = ''
--  --      )
--		--LEFT JOIN #TempDataLocationFIFO rc ON rc.Material = d.MaterialReplace AND rc.Plant = p.Plant AND rc.Sloc = d.Sloc  --AND rc.RowNum = 1
--  --      INNER JOIN tblTypeFrequency  fre ON p.Plant = fre.Plant
--  --          AND d.MaterialReplace = fre.Material AND d.Sloc = fre.Sloc
--  --          AND (
--  --              @isJIT IS NULL
--  --              OR (@isJIT = 1 AND fre.Frequency = 'JIT')
--  --              OR (@isJIT = 0 AND fre.Frequency <> 'JIT')
--  --          )
--  --      LEFT JOIN tblQM  q ON p.Plant = q.Plant AND d.MaterialReplace = q.Material AND (CHARINDEX('PL', q.IQCPL) > 0 
--  --               OR CHARINDEX('A1', q.IQCPL) > 0 
--  --               OR CHARINDEX('A2', q.IQCPL) > 0)
--  --      WHERE d.MaterialReplace IS NOT NULL AND d.STATUS <> 1
--    )

--	SELECT * INTO #KittingResult FROM KittingCTE 

--	SELECT *,0 AS CountQtyKittingEnough  FROM (
--        SELECT *, ROW_NUMBER() OVER (PARTITION BY LocationName ORDER BY LocationName ASC) AS rn
--        FROM #KittingResult 
--    ) AS paged
--	WHERE rn BETWEEN @StartRow AND (@StartRow + @PageSize - 1) AND
--		(
--            (PicUser = @userid OR @userid IS NULL) AND (@KittingListID IS NULL OR  KittingListID = @KittingListID)
--        )
--		AND ((@isKittingEnough = 1 AND PickedQuantity <> Quantity) or (@isKittingEnough = 0))
--        AND (
--            Barcode = @barcode OR @barcode = ''
--        )
--        AND (
--            Material = @material OR @material = ''
--        )
--        AND (
--            Model LIKE '%' + @model + '%' OR @model = ''
--        )
--        AND (
--            Descriptions LIKE '%' + @reason + '%' OR @reason = ''
--        )
--        AND (
--            UploadNo LIKE '%' + @uploadno + '%' OR @uploadno = ''
--        )
--		AND (
--            LocationName = @LocationName OR @LocationName = ''
--        )
--        AND (IsUrgent = @isUrgent OR @isUrgent IS NULL)
--		AND Quantity <> 0
--		AND ((@isDownstairs = 1 AND UnitRc <= 2) OR @isDownstairs = 0)
--		ORDER BY ReceivingCardDate,UnitRc,Deliverydate ASC,Time,CASE WHEN CurrentQuantity < TotalQuantity THEN 0 ELSE 1 END
     
--		DROP TABLE #TempStorageLastLot;
--		DROP TABLE #KittingResult;
--		DROP TABLE #TempDataLocationFIFO;
--    END
BEGIN
	DECLARE @CountQtyKitting INT;
	DECLARE @StartRow INT;
        -- Tính toán chỉ số bắt đầu của các bản ghi cần lấy
        SET @StartRow = (@PageNumber - 1) * @PageSize + 1;

		SELECT 
		t.PositionName
		,t.PIC
		,t.Material
		,t.Plant
		,t.Sloc
		,t.ReceivingCardDate
		,t.ReceivingCardTime
		,t.CurrentQuantity
		,t.TotalQuantity
		,t.Unit
		--,t.RowNum
		INTO #TempDataLocationFIFO
		FROM (
		  SELECT 
		  --top 1
		  b.Name AS 'PositionName'
				,r.PIC
				,rc.ReceivingCardDate
				,rc.ReceivingCardTime
				,rc.CurrentQuantity
				,rc.TotalQuantity
				,rc.Material
				,rc.Plant
				,rc.Sloc
				,b.Unit
				--,ROW_NUMBER() OVER (PARTITION BY rc.Material, rc.Plant, rc.Sloc ORDER BY rc.ReceivingCardDate ASC) AS RowNum
			FROM tblReceivingCard (nolock) rc 
			INNER JOIN tblBlockReceivingCard (nolock)  brc ON rc.ReceivingCardID = brc.ReceivingCardID AND rc.STATUS = 0 AND brc.STATUS = 0 AND rc.CurrentQuantity <> 0
			INNER JOIN tblBlock (nolock)  b ON brc.BlockID = b.BlockID AND b.STATUS = 0
			INNER JOIN tblRack (nolock)  r ON b.RackID = r.RackID AND r.STATUS = 0
			--- only find 1 rc to kitting
			--where rc.Material= 
			--Order by rc.ReceivingCardDate asc
			) AS t
		ORDER BY t.ReceivingCardDate ASC, Unit ASC

		create table #TempStorageLastLot (
		ReceivingCardID bigint,
		PositionName nvarchar(50),
		PIC nvarchar(50),
		Material nvarchar(50),
		Plant nvarchar(50),
		Sloc nvarchar(50),
		CreatedDate datetime)
		 CREATE NONCLUSTERED INDEX IX_TempStorageLastLot_Material_Sloc_Plant_CreatedDate
        ON #TempStorageLastLot (Material, Sloc, Plant, CreatedDate DESC);
		insert INTO #TempStorageLastLot(
		ReceivingCardID ,
		PositionName ,
		PIC ,
		Material ,
		Plant ,
		Sloc ,
		CreatedDate)
		select
		rc.ReceivingCardID,b.Name,r.PIC,rc.Material,rc.Plant,rc.Sloc,brc.CreatedDate
		FROM 
			tblReceivingCard (nolock)  rc
			INNER JOIN tblBlockReceivingCard (nolock)  brc ON rc.ReceivingCardID = brc.ReceivingCardID AND brc.STATUS = 1
			INNER JOIN tblBlock (nolock)  b ON brc.BlockID = b.BlockID AND b.STATUS = 0
			INNER JOIN tblRack (nolock)  r ON b.RackID = r.RackID AND r.STATUS = 0;     


		create table #TempSloc (Sloc nvarchar(50), Category nvarchar(50))
		


		
		insert INTO #TempSloc(Sloc, Category) SELECT   Sloc, Category  FROM tblTypeFrequency where Category = 'NG' or Category = 'PMD'
		


		
		


		CREATE TABLE #KittingResult (
    ID bigint,
    KittingListID bigint,
    Material NVARCHAR(30),
    Quantity float,
    Unit NVARCHAR(10),
    Sloc NVARCHAR(10),
    Descriptions NVARCHAR(100),
    PickedQuantity float,
    LocationName NVARCHAR(30),
    PicUser NVARCHAR(10),
    Barcode NVARCHAR(4000),
    KittingStatus tinyint,
    MaterialReplace NVARCHAR(30),
    QuantityReplace float,
    SupplyStatus tinyint,
    IsUrgent BIT,
    KittingTimeType nvarchar(5),
    KittingType tinyint,
    Model nvarchar(20),
    TIME nvarchar(6),
    Line nvarchar(10),
    Frequency nvarchar(20),
    PL NVARCHAR(10),
    Plant nvarchar(10),
    Category NVARCHAR(50),
    Reason nvarchar(100),
    UploadNo nvarchar(20),
    ReservationNo nvarchar(50),
    Deliverydate date,
    ReceivingCardDate DATE,
    ReceivingCardTime nvarchar(10),
    CurrentQuantity float,
    TotalQuantity float,
    UnitRc int
);




			if(@KittingType = 4 )
			begin
			;WITH KittingCTE AS (
        SELECT DISTINCT
            d.ID,
            d.KittingListID,
            d.Material,
            d.Quantity,
            d.Unit,
            d.Sloc,
            d.Descriptions,
            d.PickedQuantity,
			COALESCE(NULLIF(d.LocationName, ''),ISNULL(rc.PositionName,
			(select top 1 PositionName FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  order by tep.CreatedDate desc))) AS LocationName,
            COALESCE(NULLIF(d.PicUser, ''),
			(select top 1 tep.PIC FROM 
			#TempDataLocationFIFO tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  ORDER BY tep.ReceivingCardDate ASC, tep.Unit ASC, CASE WHEN tep.CurrentQuantity < tep.TotalQuantity THEN 0 ELSE 1 END),
			(select top 1 PIC FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant   order by tep.CreatedDate desc)) AS PicUser,
            d.Barcode,
            d.KittingStatus,
			d.MaterialReplace,
			d.QuantityReplace,
            d.SupplyStatus,
			d.IsUrgent,
            p.KittingTimeType,
            p.KittingType,
            p.Model,
            p.TIME,
            d.Line,
            fre.Frequency,
            CASE 
                WHEN CHARINDEX('PL', q.IQCPL) > 0 
                    OR CHARINDEX('A1', q.IQCPL) > 0 
                    OR CHARINDEX('A2', q.IQCPL) > 0 
                THEN 'PL'
                ELSE ''
            END AS PL,
            p.Plant,
            p.Category,
            d.Descriptions AS Reason,
            d.PullID AS UploadNo,
            d.ReservationNo,
            p.Deliverydate
			,rc.ReceivingCardDate
			,rc.ReceivingCardTime
			,rc.CurrentQuantity
			,rc.TotalQuantity
			,rc.Unit AS UnitRc
        FROM [dbo].[tblKittingListDetail] (nolock)  d
        INNER JOIN tblKittingList (nolock)  p ON (
         (@isDay = 0 AND p.Deliverydate >= TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '') OR ( @isDay = 1 AND p.Deliverydate = TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '')
        )
        AND (
            (@startTime IS NULL AND @endTime IS NULL)
            OR (
                DATEPART(HOUR, p.TIME) >= @startTime
                AND DATEPART(HOUR, p.TIME) <= @endTime
                AND p.TIME IS NOT NULL
            )
        )
        AND (
            @isOnTheHour IS NULL
            OR (
                (@isOnTheHour = 1 AND DATEPART(HOUR, p.TIME) IN (@startTime, @endTime)
                    AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) = '00')
                OR (@isOnTheHour = 0 AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) <> '00')
            )
            AND p.TIME IS NOT NULL
        )
        AND (
            @kittingTimeType = '' OR @kittingTimeType IS NULL OR p.KittingTimeType = @kittingTimeType
        )
        AND d.KittingListID = p.ID
        AND (
            @KittingListID IS NULL OR @KittingListID = p.ID
        )
        AND (
            p.KittingType = 3 
        )
        AND (
            p.Category LIKE '%' + @category + '%' OR @category = ''
        )
		LEFT JOIN #TempDataLocationFIFO rc ON rc.Material = d.Material AND rc.Plant = p.Plant AND rc.Sloc = d.Sloc --AND rc.RowNum = 1
        INNER JOIN tblTypeFrequency (nolock)  fre ON p.Plant = fre.Plant
            AND d.Material = fre.Material AND d.Sloc = fre.Sloc
            AND (
                @isJIT IS NULL
                OR (@isJIT = 1 AND fre.Frequency = 'JIT')
                OR (@isJIT = 0 AND fre.Frequency <> 'JIT')
            )
        LEFT JOIN tblQM (nolock) q ON p.Plant = q.Plant AND d.Material = q.Material AND (CHARINDEX('PL', q.IQCPL) > 0 
                 OR CHARINDEX('A1', q.IQCPL) > 0 
                 OR CHARINDEX('A2', q.IQCPL) > 0)
		WHERE  d.STATUS <> 1 and d.Sloc in (select Sloc from #TempSloc where Category = 'NG') ) 
		INSERT INTO #KittingResult SELECT * FROM KittingCTE

			end

			else if ( @KittingType = 5)
			begin
			;WITH KittingCTE AS (
        SELECT DISTINCT
            d.ID,
            d.KittingListID,
            d.Material,
            d.Quantity,
            d.Unit,
            d.Sloc,
            d.Descriptions,
            d.PickedQuantity,
			COALESCE(NULLIF(d.LocationName, ''),ISNULL(rc.PositionName,
			(select top 1 PositionName FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  order by tep.CreatedDate desc))) AS LocationName,
            COALESCE(NULLIF(d.PicUser, ''),
			(select top 1 tep.PIC FROM 
			#TempDataLocationFIFO tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant  ORDER BY tep.ReceivingCardDate ASC, tep.Unit ASC, CASE WHEN tep.CurrentQuantity < tep.TotalQuantity THEN 0 ELSE 1 END),
			(select top 1 PIC FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant   order by tep.CreatedDate desc)) AS PicUser,
            d.Barcode,
            d.KittingStatus,
			d.MaterialReplace,
			d.QuantityReplace,
            d.SupplyStatus,
			d.IsUrgent,
            p.KittingTimeType,
            p.KittingType,
            p.Model,
            p.TIME,
            d.Line,
            fre.Frequency,
            CASE 
                WHEN CHARINDEX('PL', q.IQCPL) > 0 
                    OR CHARINDEX('A1', q.IQCPL) > 0 
                    OR CHARINDEX('A2', q.IQCPL) > 0 
                THEN 'PL'
                ELSE ''
            END AS PL,
            p.Plant,
            p.Category,
            d.Descriptions AS Reason,
            d.PullID AS UploadNo,
            d.ReservationNo,
            p.Deliverydate
			,rc.ReceivingCardDate
			,rc.ReceivingCardTime
			,rc.CurrentQuantity
			,rc.TotalQuantity
			,rc.Unit AS UnitRc
        FROM [dbo].[tblKittingListDetail] (nolock)  d
        INNER JOIN tblKittingList (nolock)  p ON (
         (@isDay = 0 AND p.Deliverydate >= TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '') OR ( @isDay = 1 AND p.Deliverydate = TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '')
        )
        AND (
            (@startTime IS NULL AND @endTime IS NULL)
            OR (
                DATEPART(HOUR, p.TIME) >= @startTime
                AND DATEPART(HOUR, p.TIME) <= @endTime
                AND p.TIME IS NOT NULL
            )
        )
        AND (
            @isOnTheHour IS NULL
            OR (
                (@isOnTheHour = 1 AND DATEPART(HOUR, p.TIME) IN (@startTime, @endTime)
                    AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) = '00')
                OR (@isOnTheHour = 0 AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) <> '00')
            )
            AND p.TIME IS NOT NULL
        )
        AND (
            @kittingTimeType = '' OR @kittingTimeType IS NULL OR p.KittingTimeType = @kittingTimeType
        )
        AND d.KittingListID = p.ID
        AND (
            @KittingListID IS NULL OR @KittingListID = p.ID
   )
        AND (
            p.KittingType = 3 
        )
        AND (
            p.Category LIKE '%' + @category + '%' OR @category = ''
        )
		LEFT JOIN #TempDataLocationFIFO rc ON rc.Material = d.Material AND rc.Plant = p.Plant AND rc.Sloc = d.Sloc --AND rc.RowNum = 1
        INNER JOIN tblTypeFrequency (nolock)  fre ON p.Plant = fre.Plant
            AND d.Material = fre.Material AND d.Sloc = fre.Sloc
            AND (
                @isJIT IS NULL
                OR (@isJIT = 1 AND fre.Frequency = 'JIT')
                OR (@isJIT = 0 AND fre.Frequency <> 'JIT')
            )
        LEFT JOIN tblQM (nolock) q ON p.Plant = q.Plant AND d.Material = q.Material AND (CHARINDEX('PL', q.IQCPL) > 0 
                 OR CHARINDEX('A1', q.IQCPL) > 0 
                 OR CHARINDEX('A2', q.IQCPL) > 0)
		WHERE  d.STATUS <> 1 and d.Sloc in (select Sloc from #TempSloc where Category = 'PMD') ) 
		INSERT INTO #KittingResult SELECT * FROM KittingCTE
			end

			else


			Print('else')

			begin
			;WITH KittingCTE AS (
        SELECT DISTINCT
            d.ID,
            d.KittingListID,
            d.Material,
            d.Quantity,
            d.Unit,
            d.Sloc,
            d.Descriptions,
            d.PickedQuantity,
			COALESCE(NULLIF(d.LocationName, ''),ISNULL(rc.PositionName,
			(select top 1 PositionName FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant and tep.Sloc not in (select Sloc from #TempSloc)  order by tep.CreatedDate desc))) AS LocationName,
            COALESCE(NULLIF(d.PicUser, ''),
			(select top 1 tep.PIC FROM 
			#TempDataLocationFIFO tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant and tep.Sloc not in (select Sloc from #TempSloc)  ORDER BY tep.ReceivingCardDate ASC, tep.Unit ASC, CASE WHEN tep.CurrentQuantity < tep.TotalQuantity THEN 0 ELSE 1 END),
			(select top 1 PIC FROM 
			#TempStorageLastLot tep where tep.Material = d.Material AND tep.Sloc = d.Sloc AND tep.Plant = p.Plant and tep.Sloc not in (select Sloc from #TempSloc)   order by tep.CreatedDate desc)) AS PicUser,
            d.Barcode,
            d.KittingStatus,
			d.MaterialReplace,
			d.QuantityReplace,
            d.SupplyStatus,
			d.IsUrgent,
            p.KittingTimeType,
            p.KittingType,
            p.Model,
            p.TIME,
            d.Line,
            fre.Frequency,
            CASE 
                WHEN CHARINDEX('PL', q.IQCPL) > 0 
                    OR CHARINDEX('A1', q.IQCPL) > 0 
                    OR CHARINDEX('A2', q.IQCPL) > 0 
                THEN 'PL'
                ELSE ''
            END AS PL,
            p.Plant,
            p.Category,
            d.Descriptions AS Reason,
            d.PullID AS UploadNo,
            d.ReservationNo,
            p.Deliverydate
			,rc.ReceivingCardDate
			,rc.ReceivingCardTime
			,rc.CurrentQuantity
			,rc.TotalQuantity
			,rc.Unit AS UnitRc
        FROM [dbo].[tblKittingListDetail] (nolock)  d
        INNER JOIN tblKittingList (nolock)  p ON (
         (@isDay = 0 AND p.Deliverydate >= TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '') OR ( @isDay = 1 AND p.Deliverydate = TRY_CONVERT(DATE,@deliverydate) OR @deliverydate = '')
        )
        AND (
            (@startTime IS NULL AND @endTime IS NULL)
            OR (
                DATEPART(HOUR, p.TIME) >= @startTime
                AND DATEPART(HOUR, p.TIME) <= @endTime
                AND p.TIME IS NOT NULL
            )
        )
        AND (
            @isOnTheHour IS NULL
            OR (
                (@isOnTheHour = 1 AND DATEPART(HOUR, p.TIME) IN (@startTime, @endTime)
                    AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) = '00')
                OR (@isOnTheHour = 0 AND SUBSTRING(p.TIME, CHARINDEX(':', p.TIME) + 1, LEN(p.TIME) - CHARINDEX(':', p.TIME)) <> '00')
            )
            AND p.TIME IS NOT NULL
        )
        AND (
            @kittingTimeType = '' OR @kittingTimeType IS NULL OR p.KittingTimeType = @kittingTimeType
        )
        AND d.KittingListID = p.ID
        AND (
            @KittingListID IS NULL OR @KittingListID = p.ID
        )
        AND (
            p.KittingType = @KittingType OR @KittingType IS NULL
        )
        AND (
            p.Category LIKE '%' + @category + '%' OR @category = ''
        )
		LEFT JOIN #TempDataLocationFIFO rc ON rc.Material = d.Material AND rc.Plant = p.Plant AND rc.Sloc = d.Sloc --AND rc.RowNum = 1
        INNER JOIN tblTypeFrequency (nolock)  fre ON p.Plant = fre.Plant
            AND d.Material = fre.Material AND d.Sloc = fre.Sloc
            AND (
                @isJIT IS NULL
                OR (@isJIT = 1 AND fre.Frequency = 'JIT')
                OR (@isJIT = 0 AND fre.Frequency <> 'JIT')
            )
        LEFT JOIN tblQM (nolock) q ON p.Plant = q.Plant AND d.Material = q.Material AND (CHARINDEX('PL', q.IQCPL) > 0 
                 OR CHARINDEX('A1', q.IQCPL) > 0 
                 OR CHARINDEX('A2', q.IQCPL) > 0)
		WHERE  d.STATUS <> 1 and d.Sloc not in (select Sloc from #TempSloc)  ) 
		INSERT INTO #KittingResult  SELECT * FROM KittingCTE
		end


	-- ==========================================================================
	-- [SỬA 23/12/2026] Bỏ phân trang theo vị trí (ROW_NUMBER PARTITION BY LocationName,
	-- cắt rn <= @PageSize) vì làm mất RC cũ ở vị trí đông -> gợi ý sai FIFO.
	-- Thay bằng: với mỗi dòng kitting, giữ RC theo FIFO đến khi đủ tổng nhu cầu
	-- còn thiếu của mã (Material/Plant/Sloc). @PageNumber/@PageSize không còn dùng.
	-- ==========================================================================
	;WITH f AS (   -- áp các bộ lọc như cũ, chưa cắt
        SELECT * FROM #KittingResult
        WHERE ((PicUser = @userid OR @userid IS NULL) AND (@KittingListID IS NULL OR KittingListID = @KittingListID))
          AND ((@isKittingEnough = 1 AND PickedQuantity <> Quantity) OR (@isKittingEnough = 0))
          AND (Barcode = @barcode OR @barcode = '')
          AND (Material = @material OR @material = '')
          AND (Model LIKE '%' + @model + '%' OR @model = '')
          AND (Descriptions LIKE '%' + @reason + '%' OR @reason = '')
          AND (UploadNo LIKE '%' + @uploadno + '%' OR @uploadno = '')
          AND (LocationName = @LocationName OR @LocationName = '')
          AND (Line IN (SELECT value FROM STRING_SPLIT(@line, ';')) OR @line IS NULL)
          AND (IsUrgent = @isUrgent OR @isUrgent IS NULL)
          AND Quantity <> 0
          AND ((@isDownstairs = 1 AND UnitRc <= 2) OR @isDownstairs = 0)
    ),
    need AS (      -- tổng số còn thiếu của mỗi mã / Plant / Sloc
        SELECT Material, Plant, Sloc,
               SUM(CASE WHEN Quantity + ISNULL(QuantityReplace, 0) - ISNULL(PickedQuantity, 0) > 0
                        THEN Quantity + ISNULL(QuantityReplace, 0) - ISNULL(PickedQuantity, 0) ELSE 0 END) AS TotalNeed
        FROM (SELECT DISTINCT ID, Material, Plant, Sloc, Quantity, QuantityReplace, PickedQuantity FROM f) x
        GROUP BY Material, Plant, Sloc
    ),
    r AS (         -- đánh số RC theo FIFO trong từng dòng kitting, tính tồn cộng dồn phía trước
        SELECT f.*, n.TotalNeed,
               ROW_NUMBER() OVER (PARTITION BY f.ID
                                  ORDER BY f.ReceivingCardDate, f.ReceivingCardTime, f.UnitRc) AS rn,
               SUM(ISNULL(f.CurrentQuantity, 0)) OVER (PARTITION BY f.ID
                                  ORDER BY f.ReceivingCardDate, f.ReceivingCardTime, f.UnitRc
                                  ROWS UNBOUNDED PRECEDING) - ISNULL(f.CurrentQuantity, 0) AS StockBefore
        FROM f
        JOIN need n ON n.Material = f.Material AND n.Plant = f.Plant AND n.Sloc = f.Sloc
    )
	SELECT ID, KittingListID, Material, Quantity, Unit, Sloc, Descriptions, PickedQuantity,
	       LocationName, PicUser, Barcode, KittingStatus, MaterialReplace, QuantityReplace,
	       SupplyStatus, IsUrgent, KittingTimeType, KittingType, Model, TIME, Line, Frequency,
	       PL, Plant, Category, Reason, UploadNo, ReservationNo, Deliverydate,
	       ReceivingCardDate, ReceivingCardTime, CurrentQuantity, TotalQuantity, UnitRc,
	       rn, 0 AS CountQtyKittingEnough
	FROM r
	WHERE rn = 1                       -- luôn giữ RC đầu tiên (cũ nhất) của mỗi dòng
	   OR StockBefore < TotalNeed      -- giữ thêm RC cho đến khi đủ tổng nhu cầu của mã
	ORDER BY ReceivingCardDate, UnitRc, Deliverydate ASC, Time,
	         CASE WHEN CurrentQuantity < TotalQuantity THEN 0 ELSE 1 END;

		DROP TABLE #TempStorageLastLot;
		DROP TABLE #KittingResult;
		DROP TABLE #TempDataLocationFIFO;
		DROP TABLE #TempSloc
    END
GO
