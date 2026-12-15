using ControlDataSCM.Data;
using Microsoft.VisualBasic.FileIO;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Linq.Expressions;
using System.Net.Mail;
using System.Net.NetworkInformation;
using System.Runtime.Remoting.Contexts;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace ControlDataSCM
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            SetBounds(Screen.GetWorkingArea(this).Width - Width, Screen.GetWorkingArea(this).Height - Height, Width, Height);
            //check network
            if (Ping("192.168.128.1") == true)
            {
                lbthongbao.Text = "Server connected!";
                lbthongbao.ForeColor = Color.Blue;
                lbthongbao.BackColor = Color.Yellow;

                Run();
            }
            else
            {
                lbthongbao.Text = "Server Disconnect!";
                lbthongbao.ForeColor = Color.Red;
                lbthongbao.BackColor = Color.Yellow;
            }
        }
        public bool Ping(string hostName)
        {
            Ping pingSender = new Ping();
            int timeout = 120;
            PingReply reply = pingSender.Send(hostName, timeout);

            if (reply.Status == IPStatus.Success)
            {
                return true;
            }
            else
            {
                return false;
            }
        }
        string fileErr = string.Empty;
        protected void Run()
        {
            try
            {
                Log.writeLog("Run", "Function started at: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));

                string datestart = DateTime.Now.AddMinutes(-15).ToString("yyyy-MM-dd HH:mm:ss");
                string dateend = DateTime.Now.AddMinutes(15).ToString("yyyy-MM-dd HH:mm:ss");

                string path = string.Empty;
                string fileErr = "";

                string pathFile = Directory.GetCurrentDirectory() + @"\path.txt";
                if (File.Exists(pathFile))
                {
                    Log.writeLog("Run", "Reading path.txt");
                    using (StreamReader rd = new StreamReader(pathFile))
                    {
                        path = rd.ReadLine();
                    }
                }
                else
                {
                    Log.writeLog("Run", "File path.txt not found.");
                }

                if (!string.IsNullOrEmpty(path) && Directory.Exists(path))
                {
                    string[] filePaths = Directory.GetFiles(path);
                    Log.writeLog("Run", "Found " + filePaths.Length + " file(s) in path: " + path);

                    foreach (string filePath in filePaths)
                    {
                        try
                        {
                            FileInfo fi = new FileInfo(filePath);
                            fileErr = fi.Name;
                            string justFileName = fi.Name;
                            string getCatebyFileName = justFileName.Substring(0, 2);

                            Log.writeLog("Run", "Reading file: " + filePath);
                            ReadData(filePath);
                            File.Delete(filePath);
                            Log.writeLog("Run", "File deleted: " + filePath);
                        }
                        catch (Exception fileEx)
                        {
                            Log.writeLog("Run_FileProcess_" + fileErr, fileEx.ToString());
                        }
                    }
                }
                else
                {
                    Log.writeLog("Run", "Directory not found or empty path.");
                }

                Log.writeLog("Run", "Calling GETDATETOTRANSTER...");
                DataTable dt = Connect.StoreFillDS("GETDATETOTRANSTER", CommandType.StoredProcedure);
                Log.writeLog("Run", "Rows returned from GETDATETOTRANSTER: " + dt.Rows.Count);

                if (dt.Rows.Count > 0)
                {
                    foreach (DataRow dr in dt.Rows)
                    {
                        try
                        {
                            string cate = dr["SINo"].ToString().Substring(0, 2);
                            string si = dr["SINo"].ToString();
                            string strSerial = dr["Serial"].ToString();
                            string strModel = dr["Model"].ToString();
                            int id = Convert.ToInt32(dr["ID"].ToString());

                            Connect.ExecuteStore1("TRANSFERDATASCM", CommandType.StoredProcedure, cate, si, strSerial, strModel, id);
                        }
                        catch (Exception transferEx)
                        {
                            Log.writeLog("Run_TRANSFERDATASCM", transferEx.ToString());
                        }
                    }
                }

                // Gửi email nếu có dòng NG
                Log.writeLog("Run", "Checking for NG rows from tblDataVerify_Outside...");
                string sql = "SELECT * FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside] WHERE Status_Verify='NG' AND Insert_Date BETWEEN '" + datestart + "' AND '" + dateend + "'";
                DataTable dtNG = Connect.DataTable_Sql(sql);
                Log.writeLog("Run", "NG rows count: " + dtNG.Rows.Count);

                if (dtNG.Rows.Count > 0)
                {
                    try
                    {
                        string text = "";
                        DataTable dataTable = Connect.DataTable_Sql("SELECT Email FROM ESD_EMAIL");

                        if (dataTable.Rows.Count > 0)
                        {
                            for (int i = 0; i < dataTable.Rows.Count; i++)
                            {
                                text += dataTable.Rows[i]["Email"].ToString() + ",";
                            }
                            text = text.TrimEnd(',');
                        }
                        else
                        {
                            text = "Hien Nguyen Van <vanhien01.nguyen@vn.panasonic.com>,PHONG TRUONG QUOC <quocphong.truong@vn.panasonic.com>";
                        }

                        string subject = "Shipping history " + DateTime.Now.ToString("dd.MMM.yyyy hh:mm");
                        string body = this.senEmail2(dtNG);

                        Log.writeLog("Run", "Sending email to: " + text);

                        SmtpClient smtpClient = new SmtpClient("157.8.1.131");
                        MailMessage mail = new MailMessage();
                        foreach (var address in text.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
                        {
                            mail.To.Add(address.Trim());
                        }

                        mail.From = new MailAddress("psnv.isg@vn.panasonic.com", subject);
                        mail.Subject = subject;
                        mail.IsBodyHtml = true;
                        mail.Body = body;

                        smtpClient.Send(mail);
                        Log.writeLog("Run", "Email sent successfully.");
                    }
                    catch (Exception emailEx)
                    {
                        Log.writeLog("Run_EmailError", emailEx.ToString());
                    }
                }

                Log.writeLog("Run", "Execution completed.");
                Application.Exit();
                this.Close();
            }
            catch (Exception ex)
            {
                Log.writeLog("Run_Exception_" + DateTime.Now.ToString("yyyyMMddHHmmss"), ex.ToString());
                Application.Exit();
                this.Close();
            }
        }

        private void sendmail(string a,string b)
        {
            try
            {
                string sql = "SELECT * FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside] where Status_Verify='NG' and Insert_Date between '" + a + "' and '" + b + "'";
                // string sql = "SELECT top 1 * FROM [Tally_Sheet].[dbo].[tblDataVerify_Outside] where Status_Verify='NG'";
                DataTable dtNG = Connect.DataTable_Sql(sql);
                if (dtNG.Rows.Count > 0)
                {
                    string text = "";
                    DataTable dataTable = Connect.DataTable_Sql("SELECT Email, Insert_DT FROM  ESD_EMAIL");
                    bool flag = dataTable.Rows.Count > 0;
                    if (flag)
                    {
                        for (int i = 0; i < dataTable.Rows.Count; i++)
                        {
                            text = text + dataTable.Rows[i]["Email"].ToString() + ",";
                        }
                        text = text.Substring(0, text.Length - 1);
                    }
                    else
                    {
                        text = "Hien Nguyen Van <vanhien01.nguyen@vn.panasonic.com>,PHONG TRUONG QUOC <quocphong.truong@vn.panasonic.com>";
                    }
                    string text2 = "Shipping history  " + DateTime.Now.ToString("dd.MMM.yyyy hh:mm");
                    string body = this.senEmail2(dtNG);
                    string text3 = text2;
                    string text4 = "psnv.isg@vn.panasonic.com";
                    SmtpClient smtpClient = new SmtpClient("157.8.1.131");
                    text3 = text3.Replace('\r', ' ').Replace('\n', ' ');
                    MailAddress from = new MailAddress((text4 ?? "") ?? "", (text2 ?? "") ?? "");
                    smtpClient.Send(new MailMessage
                    {
                        To =
                {
                    text
                },
                        From = from,
                        Subject = text3,
                        IsBodyHtml = true,
                        Body = body
                    });
                }
            }

            catch (SmtpException smtpEx)
            {
                Log.writeLog("SMTP_ERROR", smtpEx.ToString());
            }
            catch (Exception ex)
            {
                Log.writeLog("EMAIL_GENERAL_ERROR", ex.ToString());

            }
        }
        private string senEmail2(DataTable dt)
        {
            string text = "";
            foreach (DataRow item in dt.Rows)
            {
                text = string.Concat(new object[]
                        {
                            text,
                            " <tr>\r\n                        <td class='auto-style2'>",
                            item["SINo"].ToString()
                         ,
                            "</td>\r\n                        <td class='auto-style2'>",
                             item["Model"].ToString(),
                             "</td>\r\n                        <td class='auto-style2'>",
                             item["Type"].ToString(),
                             "</td>\r\n                        <td class='auto-style2'>",
                             item["Serial"].ToString(),
                             "</td>\r\n                        <td class='auto-style2'>",
                             item["Quantity"].ToString(),
                             "</td>\r\n                        <td class='auto-style2'>",
                             item["VanningPlace"].ToString(),
                             "</td>\r\n                        <td class='auto-style2'>",
                             item["Status_Verify"].ToString(),
"                 </tr>"
                        });
            }


            return string.Concat(new string[]
            {
            "\r\n<!DOCTYPE html>\r\n\r\n<html xmlns='http://www.w3.org/1999/xhtml'>\r\n\r\n<head runat='server'>\r\n\r\n    <title></title>\r\n    <style type='text/css'>\r\n        .auto-style1 {\r\n            width: 100%;\r\n            border: 1px solid #000000;\r\n            background-color: #ffffff;\r\n        }\r\n\r\n        .auto-style2 {\r\n            text-align: center;\r\n        }\r\n\r\n        .auto-style4 {\r\n            text-align: left;\r\n        }\r\n\r\n        table, th, td {\r\n            border: 1px solid black;\r\n            border-collapse: collapse;\r\n        }\r\n\r\n        .auto-style6 {\r\n            text-align: center;\r\n            color: #0000CC;\r\n            font-size: x-large;\r\n        }\r\n\r\n        .auto-style7 {\r\n            text-align: center;\r\n            background-color: #C0C0C0;\r\n        }\r\n\r\n        .auto-style8 {\r\n            text-align: center;\r\n            background-color: #CCCCCC;\r\n        }\r\n\r\n        .auto-style9 {\r\n            text-align: center;\r\n            color: #FF0000;\r\n        }\r\n\r\n        .auto-style11 {\r\n            text-align: center;\r\n            width: 222px;\r\n        }\r\n    </style>\r\n</head>\r\n<body>\r\n    <p class='auto-style6'>            <strong>Shipping history report upload NG</strong></p>    <p class='auto-style2'>\r\n                                                                                           <strong>\r\n                                                                                               Report Time: "+DateTime.Now.ToString("ddMMyyyy hh:mm")+
            "</strong>\r\n      <table class='auto-style1'>\r\n\r\n          <tr>                     <td class='auto-style8'><strong>SINo</strong></td>            <td class='auto-style8'><strong>MODEL</strong></td>            <td class='auto-style8'><strong>TYPE</strong></td>            <td class='auto-style8'><strong>SERIAL</strong></td>      <td class='auto-style8'><strong>QUANTITY</strong></td>  <td class='auto-style8'><strong>VANNING PLACE</strong></td>  <td class='auto-style8'><strong>STATUS</strong></td>   </tr>" +
            "" +
            " \r\n\r\n  " +
           text,
            "" +
            "  </table>\r\n</body>\r\n</html>\r\n<br />\r\n"
            });
        }

        private void timer1_Tick(object sender, EventArgs e)
        {


        }
        protected void ReadData(string filepath)
        {
            int count = 0;
            if (File.Exists(filepath) == true)
            {
                if (filepath.Contains(".csv") == true)
                {
                    using (TextFieldParser parser = new TextFieldParser(filepath))
                    {
                        parser.TextFieldType = FieldType.Delimited;
                        parser.SetDelimiters(",");
                        while (!parser.EndOfData)
                        {
                            count++;
                            string sINo, model, modelQty, serial, quantity, typeScan, vanningplace, vanningdate;
                            //Processing row
                            string[] fields = parser.ReadFields();
                            if (count > 1)
                            {
                                if (!string.IsNullOrEmpty(fields[0].ToString()))
                                {
                                    string getCatebySI = fields[0].ToString().Trim().ToUpper().Substring(0, 2);

                                    switch (getCatebySI.ToUpper())
                                    {
                                        case "TV":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();

                                            //if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            //{
                                            //    vanningplace = fields[7].ToString();
                                            //}
                                            //else
                                            //{
                                            vanningplace = "JPT";
                                            // }


                                            DataTable dt = Connect.StoreFillDS("CHECKEXIST_TV", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt.Rows.Count > 0)
                                            {
                                                if (dt.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }

                                            break;
                                        case "DP":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();
                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt1 = Connect.StoreFillDS("CHECKEXIST_DP", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt1.Rows.Count > 0)
                                            {
                                                if (dt1.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }

                                            break;
                                        case "PJ":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();
                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt2 = Connect.StoreFillDS("CHECKEXIST_PT", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt2.Rows.Count > 0)
                                            {
                                                if (dt2.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }

                                            break;
                                        case "TE":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();

                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }
                                            DataTable dt3 = Connect.StoreFillDS("CHECKEXIST_TE", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt3.Rows.Count > 0)
                                            {
                                                if (dt3.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }
                                            break;
                                        case "MW":
                                            // code block
                                            sINo = fields[0];
                                            model = fields[1];
                                            modelQty = fields[2];
                                            serial = fields[3].ToString();
                                            quantity = fields[4];
                                            typeScan = fields[5];
                                            vanningdate = fields[6];
                                            if (!string.IsNullOrEmpty(fields[7]))
                                            {
                                                vanningplace = fields[7];
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt4 = Connect.StoreFillDS("CHECKEXIST_MW", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt4.Rows.Count > 0)
                                            {
                                                if (dt4.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }
                                            break;
                                        case "FB":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();

                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt5 = Connect.StoreFillDS("CHECKEXIST_FB", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt5.Rows.Count > 0)
                                            {
                                                if (dt5.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }
                                            break;
                                        case "FM":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();

                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt6 = Connect.StoreFillDS("CHECKEXIST_FB", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt6.Rows.Count > 0)
                                            {
                                                if (dt6.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }
                                            break;
                                        case "SC":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();


                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt7 = Connect.StoreFillDS("CHECKEXIST_SC", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt7.Rows.Count > 0)
                                            {
                                                if (dt7.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }
                                            break;
                                        case "SB":
                                            // code block
                                            sINo = fields[0].ToString();
                                            model = fields[1].ToString();
                                            modelQty = fields[2].ToString();
                                            serial = fields[3].ToString();
                                            quantity = fields[4].ToString();
                                            typeScan = fields[5].ToString();
                                            vanningdate = fields[6].ToString();

                                            if (!string.IsNullOrEmpty(fields[7].ToString()))
                                            {
                                                vanningplace = fields[7].ToString();
                                            }
                                            else
                                            {
                                                vanningplace = "JPT";
                                            }

                                            DataTable dt8 = Connect.StoreFillDS("CHECKEXIST_HP", CommandType.StoredProcedure, serial, model, quantity);
                                            if (dt8.Rows.Count > 0)
                                            {
                                                if (dt8.Rows[0][0].ToString() == "1")
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "OK", vanningplace, vanningdate);
                                                }
                                                else
                                                {
                                                    Connect.ExecuteStore1("tblDataVerify_Outside_INSERT", CommandType.StoredProcedure, sINo, model, modelQty, serial, quantity, typeScan, "NG", vanningplace, vanningdate);
                                                }
                                            }

                                            break;
                                        case "AI":
                                            break;
                                        case "BF":
                                            break;
                                        case "HP":
                                            break;
                                        case "IM":
                                            break;
                                    }
                                }
                            }
                        }
                    }
                }

            }
        }
    }
}
