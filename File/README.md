    public string GetExcuteScalar(string storedname, string[] parameter, object[] objVal)
    {

        OpenConnection();
        cmd = new SqlCommand(storedname, cnn);
        cmd.CommandType = CommandType.StoredProcedure;
        for (int i = 0; i < parameter.Length; i++)
        {
            cmd.Parameters.Add(new SqlParameter(parameter[i], objVal[i]));
        }
        string result = cmd.ExecuteScalar().ToString();
        CloseConnection();
        return result;


    }


    thấy tung lỗi ở dòng: string result = cmd.ExecuteScalar().ToString();

  System.Data.SqlClient.SqlException
  HResult=0x80131904
  Message=Timeout expired.  The timeout period elapsed prior to completion of the operation or the server is not responding.
  Source=.Net SqlClient Data Provider
  StackTrace:
<Cannot evaluate the exception stack trace>
