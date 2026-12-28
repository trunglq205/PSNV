 public string checklogin(string username, string password)
 {
     string result = string.Empty;
     DataTable dtResult = new DataTable();
     string strWhere = string.Empty;
     string strOrder = string.Empty;
     try
     {
         strWhere += " [Status] = 1 AND [UserName] = '" + username.Trim().Replace("'", "").Replace("\"", "") + "'";
         dtResult = BusinessRulesLocator.Conllection().GetAllList("Select * from [User] where " + strWhere);
         if (dtResult.Rows.Count == 0)
         {
             result = "0";
             //Không tồn tại tài khoản hoặc chưa được kích hoạt
         }
         else
         {
             strWhere = "[Status] = 1 AND [UserName] = '" + username.Trim().Replace("'", "").Replace("\"", "") + "' AND [Password] = '" + Common.MD5Decrypt(password) + "'";
             dtResult = BusinessRulesLocator.Conllection().GetAllList("Select * from [User] where " + strWhere);
             if (dtResult != null)
             {
                 if (dtResult.Rows.Count > 0)
                 {
                     HttpContext.Current.Session["SessionUserID"] = dtResult.Rows[0]["User_ID"].ToString();
                     HttpContext.Current.Session["SessionUserName"] = username.Trim().Replace("'", "").Replace("\"", "");
                     HttpContext.Current.Session["SessionFullName"] = dtResult.Rows[0]["FullName"].ToString();
                     HttpContext.Current.Session["Section_ID"] = dtResult.Rows[0]["Section_ID"].ToString();
                     result = "1";
                     //Login ok
                 }
                 else
                 {
                     strWhere = " [UserName] = '" + username.Trim().Replace("'", "").Replace("\"", "") + "' AND [Password] = '" + Common.MD5Decrypt(password) + "'";
                     dtResult = BusinessRulesLocator.Conllection().GetAllList("Select * from [User] where " + strWhere);
                     if (dtResult != null)
                     {
                         if (dtResult.Rows.Count > 0)
                         {
                             result = "-2";
                             //Login ok
                         }
                         else
                         {
                             result = "-1";
                         }
                     }

                     //Sai MK
                 }
             }
             //if (user.IsLockedOut)
             //{
             //    DateTime locktime = Membership.GetUser(username).LastLockoutDate;
             //    if (DateTime.Now <= locktime.AddMinutes(5))
             //    {
             //        result = locktime.AddMinutes(5).ToString("dd'/'MM'/'yyyy HH:mm:ss");
             //        MyActionPermission.WriteLogSystemLogin(0, "Login fail: username lock 10 password - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //    }
             //    else
             //    {
             //        user.UnlockUser();
             //        if (Membership.ValidateUser(username, password))
             //        {
             //            FormsAuthentication.SetAuthCookie(username, true);
             //            result = "1";
             //            MyActionPermission.WriteLogSystemLogin(0, "Login success - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //        }
             //        else
             //        {
             //            result = "-1";
             //            MyActionPermission.WriteLogSystemLogin(0, "Login fail: wrong password - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //            //Sai mật khẩu
             //        }
             //    }
             //}
             //else
             //{

             //    if (!user.IsApproved)
             //    {
             //        result = "-2";
             //        //Tài khoản chưa kích hoạt hoặc tạm thời bị khóa
             //        MyActionPermission.WriteLogSystemLogin(0, "Login fail: username lock - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //    }
             //    else
             //    {

             //        if (Membership.ValidateUser(username, password))
             //        {
             //            FormsAuthentication.SetAuthCookie(username, true);
             //            result = "1";
             //            MyActionPermission.WriteLogSystemLogin(0, "Login success - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //        }
             //        else
             //        {
             //            result = "-1";
             //            MyActionPermission.WriteLogSystemLogin(0, "Login fail: wrong password - " + username + " - " + MyUser.GetUser_IDByUserName(username), username);
             //            //Sai mật khẩu
             //        }
             //    }
             //}

         }

     }
     catch (Exception ex)
     {
         Log.writeLog("checklogin", ex.ToString());
     }
     return result;
 }
