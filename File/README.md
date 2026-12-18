case "DC": // DSC Camera
    sINo = fields[0].ToString();
    model = fields[1].ToString();
    modelQty = fields[2].ToString();
    serial = fields[3].ToString();
    quantity = fields[4].ToString();
    typeScan = fields[5].ToString();
    vanningdate = fields[6].ToString();
    vanningplace = !string.IsNullOrEmpty(fields[7].ToString()) ? fields[7].ToString() : "JPT";
    DataTable dtDC = Connect.StoreFillDS("CHECKEXIST_DC", CommandType.StoredProcedure, serial, model, quantity);
    if (dtDC.Rows.Count > 0)
    {
        string statusDC = dtDC.Rows[0][0].ToString() == "1" ? "OK" : "NG";
        Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, statusDC, vanningplace, vanningdate);
    }
    break;

case "UB": // Box Camera
    sINo = fields[0].ToString();
    model = fields[1].ToString();
    modelQty = fields[2].ToString();
    serial = fields[3].ToString();
    quantity = fields[4].ToString();
    typeScan = fields[5].ToString();
    vanningdate = fields[6].ToString();
    vanningplace = !string.IsNullOrEmpty(fields[7].ToString()) ? fields[7].ToString() : "JPT";
    DataTable dtUB = Connect.StoreFillDS("CHECKEXIST_UB", CommandType.StoredProcedure, serial, model, quantity);
    if (dtUB.Rows.Count > 0)
    {
        string statusUB = dtUB.Rows[0][0].ToString() == "1" ? "OK" : "NG";
        Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, statusUB, vanningplace, vanningdate);
    }
    break;

case "PE": // ODM_PEWVN
    sINo = fields[0].ToString();
    model = fields[1].ToString();
    modelQty = fields[2].ToString();
    serial = fields[3].ToString();
    quantity = fields[4].ToString();
    typeScan = fields[5].ToString();
    vanningdate = fields[6].ToString();
    vanningplace = !string.IsNullOrEmpty(fields[7].ToString()) ? fields[7].ToString() : "JPT";
    DataTable dtPE = Connect.StoreFillDS("CHECKEXIST_PE", CommandType.StoredProcedure, serial, model, quantity);
    if (dtPE.Rows.Count > 0)
    {
        string statusPE = dtPE.Rows[0][0].ToString() == "1" ? "OK" : "NG";
        Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, statusPE, vanningplace, vanningdate);
    }
    break;

case "IS": // Immersive Sound
    sINo = fields[0].ToString();
    model = fields[1].ToString();
    modelQty = fields[2].ToString();
    serial = fields[3].ToString();
    quantity = fields[4].ToString();
    typeScan = fields[5].ToString();
    vanningdate = fields[6].ToString();
    vanningplace = !string.IsNullOrEmpty(fields[7].ToString()) ? fields[7].ToString() : "JPT";
    DataTable dtIS = Connect.StoreFillDS("CHECKEXIST_IS", CommandType.StoredProcedure, serial, model, quantity);
    if (dtIS.Rows.Count > 0)
    {
        string statusIS = dtIS.Rows[0][0].ToString() == "1" ? "OK" : "NG";
        Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, statusIS, vanningplace, vanningdate);
    }
    break;

case "MI": // Miyotto
    sINo = fields[0].ToString();
    model = fields[1].ToString();
    modelQty = fields[2].ToString();
    serial = fields[3].ToString();
    quantity = fields[4].ToString();
    typeScan = fields[5].ToString();
    vanningdate = fields[6].ToString();
    vanningplace = !string.IsNullOrEmpty(fields[7].ToString()) ? fields[7].ToString() : "JPT";
    DataTable dtMI = Connect.StoreFillDS("CHECKEXIST_MI", CommandType.StoredProcedure, serial, model, quantity);
    if (dtMI.Rows.Count > 0)
    {
        string statusMI = dtMI.Rows[0][0].ToString() == "1" ? "OK" : "NG";
        Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, statusMI, vanningplace, vanningdate);
    }
    break;
