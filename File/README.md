Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROC [dbo].[CHECKEXIST_DP] --'PJ3320058','KV-65MZX1509',1
@strSerial nvarchar(500),
@strModel nvarchar(500),
@strquantity int

AS
	BEGIN
	declare @sumtotal int


	SET @sumtotal = (SELECT COUNT(*) FROM [FOSS1].[dbo].[tblPalletCombine_DP]
	where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

	if @strquantity = @sumtotal
		SELECT 1
	else
		SELECT 0
	
	END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROC [dbo].[TRANSFERDATASCM] --'DP','DP202505J3','%5DCCA377964','VS-SGZ20L','387742'
	@cate nvarchar(50),
	@si nvarchar(max),
	@strSerial nvarchar(50),
	@strModel nvarchar(50),
	@id int
	AS
	BEGIN
	
		declare @vanningplace nvarchar(50),@vanningdate datetime
		set @vanningplace = (SELECT 
      [VanningPlace]
     
  FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside](nolock) where ID = @id)
  set @vanningdate = (SELECT 
      [VanningDate]
     
  FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside](nolock) where ID = @id)

		if(@cate ='TV')
			BEGIN

				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
						INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
					(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_TV] (nolock)
					where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

					Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END

			END
		else if(@cate ='DP')
			BEGIN
			if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
					INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
					(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_DP] (nolock)
					where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

					Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
	END
			END
		else if (@cate = 'MW')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
							INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
							(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_MW] (nolock)
							where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

							Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'PJ')
			BEGIN
			print('vaoday')
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
					print('vaoday1')
						INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_PT] (nolock)
						where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'SB')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
						INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_HP] (nolock)
						where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'TE')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
						INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_DECT] (nolock)
						where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'FB' or @cate='FM')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
						INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_Faxboard] (nolock)
						where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))

						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'UB' or @cate = 'DC')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
	
					INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_CAM] (nolock)
	
					where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))
						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
		else if (@cate = 'P
E')
			BEGIN
				if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
					BEGIN
						INSERT INTO tblDataVerify_Transf
er(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
						(SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_PEWVN] (nolock)
						where (sSerialNo=REPLACE(@strS
erial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))
						Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
					END
			END
	END


Completion time: 2026-12-17T17:01:29.8309437+07:00
