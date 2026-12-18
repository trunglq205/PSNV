-- IS (Immersive Sound) → chung bảng SB = tblPalletCombine_HP
CREATE PROC [dbo].[CHECKEXIST_IS]
    @strSerial nvarchar(500),
    @strModel nvarchar(500),
    @strquantity int
AS
BEGIN
    declare @sumtotal int
    SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_HP]
        where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) 
        and sModelNo= CONCAT(@strModel,'-V4'))
    if @strquantity = @sumtotal SELECT 1
    else SELECT 0
END
GO

-- MI (Miyotto) → chung bảng DP = tblPalletCombine_DP
CREATE PROC [dbo].[CHECKEXIST_MI]
    @strSerial nvarchar(500),
    @strModel nvarchar(500),
    @strquantity int
AS
BEGIN
    declare @sumtotal int
    SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_DP]
        where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) 
        and sModelNo= CONCAT(@strModel,'-V4'))
    if @strquantity = @sumtotal SELECT 1
    else SELECT 0
END
GO

-- DC (DSC Camera) → tblPalletCombine_CAM
CREATE PROC [dbo].[CHECKEXIST_DC]
    @strSerial nvarchar(500),
    @strModel nvarchar(500),
    @strquantity int
AS
BEGIN
    declare @sumtotal int
    SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_CAM]
        where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) 
        and sModelNo= CONCAT(@strModel,'-V4'))
    if @strquantity = @sumtotal SELECT 1
    else SELECT 0
END
GO

-- UB (Box Camera) → tblPalletCombine_CAM
CREATE PROC [dbo].[CHECKEXIST_UB]
    @strSerial nvarchar(500),
    @strModel nvarchar(500),
    @strquantity int
AS
BEGIN
    declare @sumtotal int
    SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_CAM]
        where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) 
        and sModelNo= CONCAT(@strModel,'-V4'))
    if @strquantity = @sumtotal SELECT 1
    else SELECT 0
END
GO

-- PE (ODM_PEWVN) → tblPalletCombine_PEWVN
CREATE PROC [dbo].[CHECKEXIST_PE]
    @strSerial nvarchar(500),
    @strModel nvarchar(500),
    @strquantity int
AS
BEGIN
    declare @sumtotal int
    SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_PEWVN]
        where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) 
        and sModelNo= CONCAT(@strModel,'-V4'))
    if @strquantity = @sumtotal SELECT 1
    else SELECT 0
END
GO
