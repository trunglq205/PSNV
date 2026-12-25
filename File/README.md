_date.Substring(_date.IndexOf("/") + 1, 2) + "/" + Untilities.Left(_date, _date.IndexOf("/")) + "/20" + dt.Rows[i]["LotNo"].ToString().Trim().Substring(0, 2) + _date.Substring(_date.IndexOf(" ")),
