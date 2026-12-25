 if (type == "KHSX")
                {
                    for (int i = dt.Rows.Count - 1; i >= 0; i--)
                    {
                        _date = dt.Rows[i]["Product_Date"].ToString().Trim();
                        //Tuan Anh sua update cho nam moi
                        //int _yearnow = DateTime.Now.Year + 1;

                        if (_print.PartCard_ROM_Add_new(dt.Rows[i]["LotNo"].ToString().Trim().ToUpper(),
                            dt.Rows[i]["Model"].ToString().Trim().ToUpper(),
                            _date.Substring(_date.IndexOf("/") + 1, 2) + "/" + Untilities.Left(_date, _date.IndexOf("/")) + "/" + DateTime.Now.Year + _date.Substring(_date.IndexOf(" ")),
                            float.Parse(dt.Rows[i]["Quantity"].ToString().Trim().ToUpper()),
                            Untilities._login.UserID, dt.Rows[i]["Line"].ToString().Trim().ToUpper()) == true)
                       
                            _count = _count + 1;
                    }
                }
