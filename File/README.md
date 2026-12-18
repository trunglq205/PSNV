else if (@cate = 'IS')
    BEGIN
        if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
            BEGIN
                INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
                (SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_HP] (nolock)
                where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))
                Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
            END
    END
else if (@cate = 'MI')
    BEGIN
        if not exists (SELECT 1 FROM tblDataVerify_Transfer where ((SerialNo=REPLACE(@strSerial,'%','')) or SourcePalletID=@strSerial or SerialOuter=@strSerial) and Model= CONCAT(@strModel,'-V4'))
            BEGIN
                INSERT INTO tblDataVerify_Transfer(SI,VanningPlace,VanningDate,Model,SerialNo,SourcePalletID,SerialOuter)
                (SELECT @si,@vanningplace,@vanningdate, sModelNo,sSerialNo,Source_pallet,SERIAL_OUTER FROM [FOSS1].[dbo].[tblPalletCombine_DP] (nolock)
                where (sSerialNo=REPLACE(@strSerial,'%','') or Source_pallet=@strSerial or SERIAL_OUTER=@strSerial) and sModelNo= CONCAT(@strModel,'-V4'))
                Update tblDataVerify_Outside SET Status_Transfer='Y' WHERE ID = @id
            END
    END
