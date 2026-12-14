using EleavePsnv.DataBase;
using EleavePsnv.FormReport;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OleDb;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using ClosedXML.Excel;
using DocumentFormat.OpenXml.Spreadsheet;

namespace EleavePsnv.FormPhanCa
{
    public partial class UploadShift : BasePage
    {
        public DataTable datatable_plan = new DataTable();
        public string currentlanguage = "";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.Cookies["lang"] != null)
            {
                currentlanguage = Request.Cookies["lang"].Value;
            }


            string userlogin;

            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                userlogin = Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }


            if (!IsPostBack)
            {

                
                string Department = Db_connect.querygetscalra($"SELECT  [department] FROM hrdigital_userinfor where UserID = '{userlogin}'").ToString();

                 var rstemp  = Db_connect.querygetscalra($"SELECT TOP 1 Department FROM SpecialUser where UserID = '{userlogin}'");
                if(rstemp != null)
                {
                    Department = rstemp.ToString();
                }

                txb_department.Value = Department;
                ddl_line.Items.Clear();
                DataTable dt = CommonFormReport.Load_Section_LineMaster(txb_department.Value.Trim());
                ddl_section.DataSource = dt;
                ddl_section.DataValueField = "Section";
                ddl_section.DataTextField = "Section";
                ddl_section.DataBind();
            }

            string department = txb_department.Value.Trim();
            string section = ddl_section.SelectedValue;
            string line = ddl_line.SelectedValue;


            if (department == "--Select Department--")
            {
                department = "";
            }
            if (section == "--Select Section--")
            {
                section = "";
            }
            if (line == "--Select Line--")
            {
                line = "";
            }



            if (input_startdate.Value == "" || input_enddate.Value == "")
            {
                datatable_plan = Db_connect.StoreFillDS("Load_Data_Shift_Init", CommandType.StoredProcedure, department, section, line, userlogin);
            }
            else
            {
                string[] arrystart = input_startdate.Value.Trim().Split('-');
                string[] arryend = input_enddate.Value.Trim().Split('-');
                string datestart = arrystart[2] + "-" + arrystart[1] + "-" + arrystart[0];
                string enddate = arryend[2] + "-" + arryend[1] + "-" + arryend[0];
                datatable_plan = Db_connect.StoreFillDS("Load_Data_Shift", CommandType.StoredProcedure, datestart, enddate, department, section, line, userlogin);
            }





           

        }
        //protected void ddl_department_SelectedIndexChanged(object sender, EventArgs e)
        //{

        //}
        protected void ddl_section_SelectedIndexChanged(object sender, EventArgs e)
        {
            DataTable dt = CommonFormReport.Load_Line_LineMaster(txb_department.Value.Trim(), ddl_section.SelectedValue);
            ddl_line.DataSource = dt;
            ddl_line.DataValueField = "LineName";
            ddl_line.DataTextField = "LineName";
            ddl_line.DataBind();
        }
        protected void btn_search_Click(object sender, EventArgs e)
        {
            loaddatashift();
        }
        private void loaddatashift()
        {
            string userlogin;

            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                userlogin = Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }

            string department = txb_department.Value.Trim();
            string section = ddl_section.SelectedValue;
            string line = ddl_line.SelectedValue;


            if (department == "--Select Department--")
            {
                department = "";
            }
            if (section == "--Select Section--")
            {
                section = "";
            }
            if (line == "--Select Line--")
            {
                line = "";
            }
            if (input_startdate.Value == "" || input_enddate.Value == "")
            {
                string message = "Chưa chọn ngày bắt đầu và kết thúc";
                string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            }
            else
            {
                string[] arrystart = input_startdate.Value.Trim().Split('-');
                string[] arryend = input_enddate.Value.Trim().Split('-');
                string datestart = arrystart[2] + "-" + arrystart[1] + "-" + arrystart[0];
                string enddate = arryend[2] + "-" + arryend[1] + "-" + arryend[0];
                datatable_plan = Db_connect.StoreFillDS("Load_Data_Shift", CommandType.StoredProcedure, datestart, enddate, department, section, line, userlogin);
            }
        }

        private void ReadDataCsv(string filePath)
        {
            string userlogin = "";
            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                userlogin = Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }
            //try
            //{
                string connectionString = $"Provider=Microsoft.ACE.OLEDB.12.0;Data Source={filePath};Extended Properties=\"Excel 12.0 Xml;HDR=YES;IMEX=1;\"";
                DataTable dt = new DataTable();
                using (OleDbConnection connection = new OleDbConnection(connectionString))
                {
                    connection.Open();
                    DataTable dtSheet = connection.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, null);
                    if (dtSheet != null)
                    {
                        string sheetName = dtSheet.Rows[0]["TABLE_NAME"].ToString();

                        string query = $"SELECT * FROM [{sheetName}] where Department <> ''";
                        using (OleDbDataAdapter adapter = new OleDbDataAdapter(query, connection))
                        {
                            adapter.Fill(dt);
                        }
                    }
                }
                if (dt.Rows.Count > 0)
                {
                    List<string> ListError = new List<string>();
                    DataRow infordatetime = dt.Rows[0];
                    if (infordatetime["DateStart"].ToString().Trim() == "" || infordatetime["DateEnd"].ToString().Trim() == "")
                    {
                        string message = "Chưa nhập thông tin ngày bắt đầu và kết thúc trong file upload";
                        string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                    }
                    else
                    {
                        // Kiểm tra rule
                        DateTime DateStart;
                        DateTime DateEnd;

                        DateStart = DateTime.Parse(infordatetime["DateStart"].ToString());
                        DateEnd = DateTime.Parse(infordatetime["DateEnd"].ToString());

                        //DateEnd = (DateTime)infordatetime["DateEnd"];

                        // Chỉ cho phép cập nhật muộn nhất là sáng thứ 2 trong tuần
                        //DateTime datetimenow = DateTime.Now;
                        //if(datetimenow.Month == DateStart.Month && datetimenow.Year == DateStart.Year)
                        //{
                        //    int weekcurrent = GetWeekOfMonth(datetimenow);
                        //    int weekplan = GetWeekOfMonth(DateStart);
                        //    if (weekplan < weekcurrent || (weekplan == weekcurrent && datetimenow.DayOfWeek == DayOfWeek.Monday && datetimenow.Hour > 11 ) || (weekplan == weekcurrent && datetimenow.DayOfWeek != DayOfWeek.Monday))
                        //    {
                        //        string messageerr = "Thời gian Upload không hợp lệ(Thời gian Upload phân ca muộn nhất vào sáng thứ 2 của tuần làm việc)";
                        //        string  scripterr = $"alert('{HttpUtility.JavaScriptStringEncode(messageerr)}');";
                        //        ClientScript.RegisterStartupScript(this.GetType(), "alert", scripterr, true);
                        //        return;
                        //    }
                        //}
                        //else
                        //{

                        //}

                        //if (datetimenow.DayOfWeek == DayOfWeek.Monday)
                        //{
                        //    if (datetimenow.ToString("yyyy-MM-dd") == DateStart.ToString("yyyy-MM-dd") && datetimenow.Hour >= 12)
                        //    {
                        //        string message = "Phải đăng kí ca từ tuần trước hoặc trước 12h thứ ngày thứ 2 ";
                        //        string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                        //        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                        //    }
                        //}



                        // Đổi line lấy từ code anh Minh
                        DataTable dt_check_doitenline = new DataTable();
                        DataTable dt_update_doitenline = new DataTable();
                        int count_doiline = 0;
                        //
                        DataTable dt_new_line = new DataTable();
                        dt_new_line.Columns.Add("Userid", typeof(String));
                        dt_new_line.Columns.Add("Section2", typeof(String));
                        dt_new_line.Columns.Add("Department2", typeof(String));
                        dt_new_line.Columns.Add("Approved1", typeof(String));
                        dt_new_line.Columns.Add("Approved1b", typeof(String));
                        dt_new_line.Columns.Add("Email1", typeof(String));
                        dt_new_line.Columns.Add("Approved2", typeof(String));
                        dt_new_line.Columns.Add("Approved2b", typeof(String));
                        dt_new_line.Columns.Add("Email2", typeof(String));
                        dt_new_line.Columns.Add("Linename2", typeof(String));


                        //Tạo bảng dữ liệu cho bulk coppy
                        DataTable datasave = new DataTable();
                        datasave.Columns.Add("Number_ID");
                        datasave.Columns.Add("CodeEmp");
                        datasave.Columns.Add("ProfileName");
                        datasave.Columns.Add("DateStart");
                        datasave.Columns.Add("DateEnd");
                        datasave.Columns.Add("TypeVN");
                        datasave.Columns.Add("thu2");
                        datasave.Columns.Add("ngaythu2");
                        datasave.Columns.Add("thu3");
                        datasave.Columns.Add("ngaythu3");
                        datasave.Columns.Add("thu4");
                        datasave.Columns.Add("ngaythu4");
                        datasave.Columns.Add("thu5");
                        datasave.Columns.Add("ngaythu5");
                        datasave.Columns.Add("thu6");
                        datasave.Columns.Add("ngaythu6");
                        datasave.Columns.Add("thu7");
                        datasave.Columns.Add("ngaythu7");
                        datasave.Columns.Add("ChuNhat");
                        datasave.Columns.Add("ngaychunhat");
                        datasave.Columns.Add("WorkHours");
                        datasave.Columns.Add("userid");
                        datasave.Columns.Add("Section");
                        datasave.Columns.Add("WeekNo");
                        datasave.Columns.Add("LineName");
                        datasave.Columns.Add("DepartMent");
                        Dictionary<string, DateTime?> plandate = new Dictionary<string, DateTime?>();
                        plandate.Add("Monday", null);
                        plandate.Add("Tuesday", null);
                        plandate.Add("Wednesday", null);
                        plandate.Add("Thursday", null);
                        plandate.Add("Friday", null);
                        plandate.Add("Saturday", null);
                        plandate.Add("Sunday", null);
                        string WeekNo = infordatetime["week"].ToString().Trim();
                        for (DateTime i = DateStart; i <= DateEnd; i = i.AddDays(1))
                        {
                            plandate[i.DayOfWeek.ToString()] = i;
                        }
                        int index = 0;
                        foreach (DataRow row in dt.Rows)
                        {
                            if (index > 0)
                            {
                                var checkdupplicatecsv = datasave.AsEnumerable().Where(c => c["CodeEmp"].ToString() == row[0].ToString().Trim()).Select(c => c["CodeEmp"].ToString()).FirstOrDefault();
                                if (checkdupplicatecsv == null)
                                {
                                    string query = $"SELECT top 1 1 FROM PhanCa where CodeEmp = '{row[0].ToString().Trim()}' and DateStart = '{DateStart.ToString("yyyy-MM-dd")}' and DateEnd = '{DateEnd.ToString("yyyy-MM-dd")}' and Flag_del <> 2";
                                    var rs = Db_connect.querygetscalra(query);
                                    if (rs != null)
                                    {
                                        ListError.Add(row[0].ToString().Trim() + ": " + "Trùng dữ liệu trong database");
                                    }
                                    else
                                    {
                                        DataRow rowsave = datasave.NewRow();
                                        rowsave["Number_ID"] = null;
                                        rowsave["CodeEmp"] = row[0].ToString().Trim();
                                        rowsave["ProfileName"] = row[1].ToString().Trim();
                                        rowsave["DateStart"] = DateStart;
                                        rowsave["DateEnd"] = DateEnd;
                                        rowsave["TypeVN"] = "";
                                        rowsave["thu2"] = row[4].ToString().Trim();
                                        rowsave["ngaythu2"] = plandate["Monday"];
                                        rowsave["thu3"] = row[5].ToString().Trim();
                                        rowsave["ngaythu3"] = plandate["Tuesday"];
                                        rowsave["thu4"] = row[6].ToString().Trim();
                                        rowsave["ngaythu4"] = plandate["Wednesday"];
                                        rowsave["thu5"] = row[7].ToString().Trim();
                                        rowsave["ngaythu5"] = plandate["Thursday"];
                                        rowsave["thu6"] = row[8].ToString().Trim();
                                        rowsave["ngaythu6"] = plandate["Friday"];
                                        rowsave["thu7"] = row[9].ToString().Trim();
                                        rowsave["ngaythu7"] = plandate["Saturday"];
                                        rowsave["ChuNhat"] = row[10].ToString().Trim();
                                        rowsave["ngaychunhat"] = plandate["Sunday"];
                                        rowsave["WorkHours"] = 0;
                                        rowsave["userid"] = userlogin;
                                        rowsave["Section"] = row[13].ToString().Trim();
                                        rowsave["WeekNo"] = WeekNo;
                                        rowsave["LineName"] = row[12].ToString().Trim();
                                        rowsave["DepartMent"] = row[14].ToString().Trim();
                                        datasave.Rows.Add(rowsave);

                                        dt_check_doitenline = Db_connect.StoreFillDS("HR_check_danhsach_doiline", System.Data.CommandType.StoredProcedure, row[0].ToString().Trim(), row[12].ToString().Trim());
                                        if (dt_check_doitenline.Rows[0][0].ToString() == "1")
                                        {
                                            //Userid,Section,Department,Approved1,Approved1b,Email1,Approved2,Approved2b,Email2,Linename
                                            string _bophan = dt_check_doitenline.Rows[0][1].ToString().Trim();
                                            string _phongban = dt_check_doitenline.Rows[0][2].ToString().Trim();
                                            string _pheduyet1 = dt_check_doitenline.Rows[0][3].ToString().Trim();
                                            string _pheduyet1b = dt_check_doitenline.Rows[0][4].ToString().Trim();
                                            string _email1 = dt_check_doitenline.Rows[0][5].ToString().Trim();
                                            string _pheduyet2 = dt_check_doitenline.Rows[0][6].ToString().Trim();
                                            string _pheduyet2b = dt_check_doitenline.Rows[0][7].ToString().Trim();
                                            string _email2 = dt_check_doitenline.Rows[0][8].ToString().Trim();
                                            dt_new_line.Rows.Add(row[0].ToString().Trim(), _bophan, _phongban, _pheduyet1, _pheduyet1b, _email1, _pheduyet2, _pheduyet2b, _email2, row[12].ToString().Trim());
                                        }
                                    }
                                }
                                else
                                {
                                    ListError.Add(row[0].ToString().Trim() + ": " + "Trùng dữ liệu trong file upload");
                                }
                            }
                            index++;
                        }
                        Digital_Common.bulkcoppy("PhanCa", datasave);

                        for (int k = 0; k < dt_new_line.Rows.Count; k++)
                        {
                            try
                            {
                                string manhanvien_ = dt_new_line.Rows[k][0].ToString();
                                string bophan_ = dt_new_line.Rows[k][1].ToString();
                                string phongban_ = dt_new_line.Rows[k][2].ToString();
                                string pheduyet1_ = dt_new_line.Rows[k][3].ToString();
                                string pheduyet1b_ = dt_new_line.Rows[k][4].ToString();
                                string email1_ = dt_new_line.Rows[k][5].ToString();
                                string pheduyet2_ = dt_new_line.Rows[k][6].ToString();
                                string pheduyet2b_ = dt_new_line.Rows[k][7].ToString();
                                string email2_ = dt_new_line.Rows[k][8].ToString();
                                string tenlinemoi = dt_new_line.Rows[k][9].ToString();
                                dt_update_doitenline = Db_connect.StoreFillDS("HR_update_doiline", System.Data.CommandType.StoredProcedure, manhanvien_, bophan_, phongban_, pheduyet1_, pheduyet1b_, email1_, pheduyet2_, pheduyet2b_, email2_, tenlinemoi);
                                if (dt_update_doitenline.Rows[0][0].ToString() == "1")
                                {
                                    count_doiline = count_doiline + 1;
                                }
                            }
                            catch (Exception)
                            {
                               
                            }
                           
                        }
                        if (ListError.Count > 0)
                        {
                            Digital_Common.SendDataToClient(ListError, Server, Response, "Thông tin lỗi");
                        }
                        string message = $"Đã thêm mới{datasave.Rows.Count} dữ liệu phân ca. Có {count_doiline} đổi Line";
                        string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                    }
                }
            //}
            //catch (Exception ex)
            //{
            //    string message = ex.Message;
            //    string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
            //    ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            //}
        }
        protected void btn_example_Click(object sender, EventArgs e)
        {
            string[] arrdayofweek = new string[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };
            string useridsession = "";

            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                useridsession = HttpContext.Current.Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }
            if (input_startdate.Value.Trim() == "" || input_enddate.Value.Trim() == "")
            {
                string message = "Chưa chọn thời gian bắt đầu và kết thúc";
                string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            }
            else
            {
                string[] arrStart = input_startdate.Value.Trim().Split('-');
                string[] arrEnd = input_enddate.Value.Trim().Split('-');
                DateTime DateStart = new DateTime(int.Parse(arrStart[2]), int.Parse(arrStart[1]), int.Parse(arrStart[0]));
                DateTime DateEnd = new DateTime(int.Parse(arrEnd[2]), int.Parse(arrEnd[1]), int.Parse(arrEnd[0]));
                int weekOfMonth = GetWeekOfMonth(DateStart);
                int weekOfMonthend = GetWeekOfMonth(DateEnd);
                if (DateEnd.DayOfWeek.ToString() == "Sunday")
                {
                    weekOfMonthend--;
                }
                if (DateStart.Month != DateEnd.Month || DateStart.Year != DateEnd.Year)
                {
                    string message = "Chọn 1 tháng thôi";
                    string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                    ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                }

                else if (weekOfMonth != weekOfMonthend)
                {
                    string message = "Chọn 1 tuần thôi";
                    string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                    ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                }

                else
                {
                    string department = txb_department.Value.Trim();
                    string section = ddl_section.SelectedValue;
                    string line = ddl_line.SelectedValue;


                    if (department == "--Select Department--")
                    {
                        department = "";
                    }
                    if (section == "--Select Section--")
                    {
                        section = "";
                    }
                    if (line == "--Select Line--")
                    {
                        line = "";
                    }
                    Dictionary<string, DateTime?> dayofweek = new Dictionary<string, DateTime?>();
                    for (DateTime i = DateStart; i <= DateEnd; i = i.AddDays(1))
                    {
                        if (!dayofweek.ContainsKey(i.DayOfWeek.ToString()))
                        {
                            dayofweek.Add(i.DayOfWeek.ToString(), i);
                        }
                    }
                    Dictionary<string, DateTime?> alldayoffweek = new Dictionary<string, DateTime?>();
                    alldayoffweek.Add("Monday", null);
                    alldayoffweek.Add("Tuesday", null);
                    alldayoffweek.Add("Wednesday", null);
                    alldayoffweek.Add("Thursday", null);
                    alldayoffweek.Add("Friday", null);
                    alldayoffweek.Add("Saturday", null);
                    alldayoffweek.Add("Sunday", null);
                    foreach (KeyValuePair<string, DateTime?> item in dayofweek)
                    {
                        alldayoffweek[item.Key] = item.Value;
                    }
                    using (var workbook = new XLWorkbook())
                    {
                        var worksheet = workbook.Worksheets.Add("data");
                        // Thêm tiêu đề vào worksheet
                        worksheet.Cell("A1").Value = "CodeEmp";
                        worksheet.Cell("B1").Value = "ProfileName";
                        worksheet.Cell("C1").Value = "DateStart";
                        worksheet.Cell("D1").Value = "DateEnd";
                        worksheet.Cell("E1").Value = "Monday";
                        worksheet.Cell("F1").Value = "Tuesday";
                        worksheet.Cell("G1").Value = "Wednesday";
                        worksheet.Cell("H1").Value = "Thursday";
                        worksheet.Cell("I1").Value = "Friday";
                        worksheet.Cell("J1").Value = "Saturday";
                        worksheet.Cell("K1").Value = "Sunday";
                        worksheet.Cell("L1").Value = "week";
                        worksheet.Cell("M1").Value = "LineName";
                        worksheet.Cell("N1").Value = "Section";
                        worksheet.Cell("O1").Value = "Department";
                        worksheet.Cell("P1").Value = "userid";

                        worksheet.Cell("A2").Value = "";
                        worksheet.Cell("B2").Value = "";
                        worksheet.Cell("C2").Value = DateStart;
                        worksheet.Cell("D2").Value = DateEnd;
                        worksheet.Cell("E2").Value = alldayoffweek["Monday"];
                        worksheet.Cell("F2").Value = alldayoffweek["Tuesday"];
                        worksheet.Cell("G2").Value = alldayoffweek["Wednesday"];
                        worksheet.Cell("H2").Value = alldayoffweek["Thursday"];
                        worksheet.Cell("I2").Value = alldayoffweek["Friday"];
                        worksheet.Cell("J2").Value = alldayoffweek["Saturday"];
                        worksheet.Cell("K2").Value = alldayoffweek["Sunday"];
                        worksheet.Cell("L2").Value = weekOfMonth;
                        worksheet.Cell("M2").Value = line;
                        worksheet.Cell("N2").Value = section;
                        worksheet.Cell("O2").Value = department;
                        worksheet.Cell("P2").Value = useridsession;

                        worksheet.Cell("C2").Style.NumberFormat.Format = "dd/mm/yyyy";
                        worksheet.Cell("D2").Style.NumberFormat.Format = "dd/mm/yyyy";

                        var range = worksheet.Range("A1:P2");
                        range.Style.Fill.BackgroundColor = XLColor.LightGreen;
                        range.Style.Font.FontSize = 11;
                        range.Style.Font.Bold = true;
                        range.Style.Border.InsideBorder = XLBorderStyleValues.Thin;
                        range.Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
                        range.Style.Alignment.SetHorizontal(XLAlignmentHorizontalValues.Center);
                        worksheet.Columns().AdjustToContents();

                        Response.Clear();
                        Response.Buffer = true;
                        Response.AddHeader("content-disposition", "attachment;filename=MasterShift.xlsx");
                        Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                        // Ghi workbook vào MemoryStream
                        using (var memoryStream = new MemoryStream())
                        {
                            workbook.SaveAs(memoryStream);
                            memoryStream.WriteTo(Response.OutputStream);
                        }

                        Response.End();
                    }


                    //CommonFormReport.ExportHTML(filename, filepath, Header);
                }
            }
        }
        static int GetWeekOfMonth(DateTime date)
        {
            // Ngày đầu tiên của tháng
            DateTime firstDayOfMonth = new DateTime(date.Year, date.Month, 1);

            // Ngày của tuần đầu tiên của tháng
            DayOfWeek firstDayOfWeek = firstDayOfMonth.DayOfWeek;

            // Tính số tuần trong tháng
            int weekOfMonth = (date.Day + (int)firstDayOfWeek - 1) / 7 + 1;
            return weekOfMonth;
        }
        protected void btn_import_Click(object sender, EventArgs e)
        {
            if (fileUpload_Shift.HasFile && Path.GetExtension(fileUpload_Shift.FileName).Equals(".xlsx", StringComparison.OrdinalIgnoreCase))
            {
                string filePath = Server.MapPath("~/UploadsMasterApprove/") + DateTime.Now.ToString("dd_MM_yyyy_HH_mm_ss") + fileUpload_Shift.FileName;
                fileUpload_Shift.SaveAs(filePath);
                ReadDataCsv(filePath);
                File.Delete(filePath);
            }
        }
        [WebMethod()]
        public static void delete_data_request(string userid, string requestid)
        {

            string userlogin = "";
            if (!string.IsNullOrEmpty(Convert.ToString(HttpContext.Current.Session["digital_userid"])))
            {
                userlogin = HttpContext.Current.Session["digital_userid"].ToString();
            }
            else
            {
                HttpContext.Current.Response.Redirect("/FormCommon/LoginForm");
                return;
            }

            if (userlogin.Trim() != userid.Trim())
            {
                HttpContext.Current.Response.Redirect("/FormCommon/LoginForm");
                return;
            }
            Db_connect.excutenonquerry("Delete_Data_Shift", CommandType.StoredProcedure, userlogin, requestid);

        }
        [WebMethod()]
        public static string LoadDataSelected(string requestid)
        {
            string userlogin = "";
            if (!string.IsNullOrEmpty(Convert.ToString(HttpContext.Current.Session["digital_userid"])))
            {
                userlogin = HttpContext.Current.Session["digital_userid"].ToString();
            }
            else
            {
                HttpContext.Current.Response.Redirect("/FormCommon/LoginForm");
                return null;
            }

            DataSet ds = Db_connect.StoreFillDataSet("LoadDataSelectedShift", CommandType.StoredProcedure, int.Parse(requestid));

            DataTable dt = ds.Tables[0];

            //DataRow dr = ds.Tables[1].NewRow();

            //dr["ShiftName"] = "---Select Shift---";

            //ds.Tables[1].Rows.Add(dr);


            var MasterShift = ds.Tables[1].AsEnumerable().Select(p=> p["ShiftName"].ToString());

            


            var data = new
            {
                UserID = dt.Rows[0]["CodeEmp"].ToString(),
                UserName = dt.Rows[0]["ProfileName"].ToString(),
                DateStart = ((DateTime)dt.Rows[0]["DateStart"]).ToString("dd-MM-yyyy"),
                DateEnd = ((DateTime)dt.Rows[0]["DateEnd"]).ToString("dd-MM-yyyy"),
                thu2 = dt.Rows[0]["thu2"].ToString(),
                thu3 = dt.Rows[0]["thu3"].ToString(),
                thu4 = dt.Rows[0]["thu4"].ToString(),
                thu5 = dt.Rows[0]["thu5"].ToString(),
                thu6 = dt.Rows[0]["thu6"].ToString(),
                thu7 = dt.Rows[0]["thu7"].ToString(),
                chunhat = dt.Rows[0]["ChuNhat"].ToString(),
                DepartMent = dt.Rows[0]["DepartMent"].ToString(),
                Section = dt.Rows[0]["Section"].ToString(),
                LineName = dt.Rows[0]["LineName"].ToString(),
                MasterShift = MasterShift,

            };

            string rs = Newtonsoft.Json.JsonConvert.SerializeObject(data);
            return rs;

        }
        [WebMethod()]
        public static string update_data_request(string requestid,string thu2,string thu3,string thu4,string thu5,string thu6,string thu7,string chunhat,string section,string line,string reason,string codeemployee)
        {
            string userlogin = "";
            if (!string.IsNullOrEmpty(Convert.ToString(HttpContext.Current.Session["digital_userid"])))
            {
                userlogin = HttpContext.Current.Session["digital_userid"].ToString();
            }
            else
            {
                HttpContext.Current.Response.Redirect("/FormCommon/LoginForm");
                return null;
            }

           
            int rs = Db_connect.excutenonquerry("Update_Request_Shift",CommandType.StoredProcedure,int.Parse(requestid),thu2,thu3,thu4,thu5,thu6,thu7,chunhat,section,line,userlogin,reason);


            DataTable dt_new_line = new DataTable();
            dt_new_line.Columns.Add("Userid", typeof(String));
            dt_new_line.Columns.Add("Section2", typeof(String));
            dt_new_line.Columns.Add("Department2", typeof(String));
            dt_new_line.Columns.Add("Approved1", typeof(String));
            dt_new_line.Columns.Add("Approved1b", typeof(String));
            dt_new_line.Columns.Add("Email1", typeof(String));
            dt_new_line.Columns.Add("Approved2", typeof(String));
            dt_new_line.Columns.Add("Approved2b", typeof(String));
            dt_new_line.Columns.Add("Email2", typeof(String));
            dt_new_line.Columns.Add("Linename2", typeof(String));

            DataTable dt_check_doitenline = Db_connect.StoreFillDS("HR_check_danhsach_doiline", System.Data.CommandType.StoredProcedure, codeemployee.Trim(), line.Trim());
            if (dt_check_doitenline.Rows[0][0].ToString() == "1")
            {
                //Userid,Section,Department,Approved1,Approved1b,Email1,Approved2,Approved2b,Email2,Linename
                string _bophan = dt_check_doitenline.Rows[0][1].ToString().Trim();
                string _phongban = dt_check_doitenline.Rows[0][2].ToString().Trim();
                string _pheduyet1 = dt_check_doitenline.Rows[0][3].ToString().Trim();
                string _pheduyet1b = dt_check_doitenline.Rows[0][4].ToString().Trim();
                string _email1 = dt_check_doitenline.Rows[0][5].ToString().Trim();
                string _pheduyet2 = dt_check_doitenline.Rows[0][6].ToString().Trim();
                string _pheduyet2b = dt_check_doitenline.Rows[0][7].ToString().Trim();
                string _email2 = dt_check_doitenline.Rows[0][8].ToString().Trim();
                dt_new_line.Rows.Add(codeemployee.Trim(), _bophan, _phongban, _pheduyet1, _pheduyet1b, _email1, _pheduyet2, _pheduyet2b, _email2, line.Trim());
            }


            for (int k = 0; k < dt_new_line.Rows.Count; k++)
            {
                try
                {
                    string manhanvien_ = dt_new_line.Rows[k][0].ToString();
                    string bophan_ = dt_new_line.Rows[k][1].ToString();
                    string phongban_ = dt_new_line.Rows[k][2].ToString();
                    string pheduyet1_ = dt_new_line.Rows[k][3].ToString();
                    string pheduyet1b_ = dt_new_line.Rows[k][4].ToString();
                    string email1_ = dt_new_line.Rows[k][5].ToString();
                    string pheduyet2_ = dt_new_line.Rows[k][6].ToString();
                    string pheduyet2b_ = dt_new_line.Rows[k][7].ToString();
                    string email2_ = dt_new_line.Rows[k][8].ToString();
                    string tenlinemoi = dt_new_line.Rows[k][9].ToString();
                    DataTable  dt_update_doitenline = Db_connect.StoreFillDS("HR_update_doiline", System.Data.CommandType.StoredProcedure, manhanvien_, bophan_, phongban_, pheduyet1_, pheduyet1b_, email1_, pheduyet2_, pheduyet2b_, email2_, tenlinemoi);
                }
                catch (Exception)
                {

                }

            }


            if (rs <= 0)
            {
                return "Fail";
            }



            return "OK";

         

           
            

        }



        protected void btn_confirmdelete_all_Click(object sender, EventArgs e)
        {
            string userlogin;
            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                userlogin = Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }
            if (input_startdate.Value == "" || input_enddate.Value == "")
            {
                string message = "Không có dữ liệu để xóa";
                string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            }
            else
            {



                string department = txb_department.Value.Trim();
                string section = ddl_section.SelectedValue;
                string line = ddl_line.SelectedValue;


                if (department == "--Select Department--")
                {
                    department = "";
                }
                if (section == "--Select Section--")
                {
                    section = "";
                }
                if (line == "--Select Line--")
                {
                    line = "";
                }



                string[] arrystart = input_startdate.Value.Trim().Split('-');
                string[] arryend = input_enddate.Value.Trim().Split('-');
                string datestart = arrystart[2] + "-" + arrystart[1] + "-" + arrystart[0];
                string enddate = arryend[2] + "-" + arryend[1] + "-" + arryend[0];
                int rs = Db_connect.excutenonquerry("Delete_Data_Shift_all", CommandType.StoredProcedure, userlogin, datestart, enddate, department, section, line);
                string message = $"Đã xóa {rs} dữ liệu phân ca";
                string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            }
        }

        protected void ckb_updateshifts_CheckedChanged(object sender, EventArgs e)
        {
            if (ckb_updateshifts.Checked)
            {
                btn_import.Visible = false;
                btn_import.Enabled = false;
                btn_update.Visible = true;
                btn_update.Enabled = true;
            }
            else
            {
                btn_update.Visible = false;
                btn_update.Enabled = false;
                btn_import.Visible = true;
                btn_import.Enabled = true;
            }
        }

        private void ReadDataCsvUpdate(string filePath)
        {
            string userlogin = "";
            if (!string.IsNullOrEmpty(Convert.ToString(Session["digital_userid"])))
            {
                userlogin = Session["digital_userid"].ToString();
            }
            else
            {
                Response.Redirect("/FormCommon/LoginForm");
                return;
            }
            try
            {
                string connectionString = $"Provider=Microsoft.ACE.OLEDB.12.0;Data Source={filePath};Extended Properties=\"Excel 12.0 Xml;HDR=YES;IMEX=1;\"";
                DataTable dt = new DataTable();
                using (OleDbConnection connection = new OleDbConnection(connectionString))
                {
                    connection.Open();
                    DataTable dtSheet = connection.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, null);
                    if (dtSheet != null)
                    {
                        string sheetName = dtSheet.Rows[0]["TABLE_NAME"].ToString();

                        string query = $"SELECT * FROM [{sheetName}] where Department <> ''";
                        using (OleDbDataAdapter adapter = new OleDbDataAdapter(query, connection))
                        {
                            adapter.Fill(dt);
                        }
                    }
                }
                if (dt.Rows.Count > 0)
                {
                    List<string> ListError = new List<string>();
                    DataRow infordatetime = dt.Rows[0];
                    if (infordatetime["DateStart"].ToString().Trim() == "" || infordatetime["DateEnd"].ToString().Trim() == "")
                    {
                        string message = "Chưa nhập thông tin ngày bắt đầu và kết thúc trong file upload";
                        string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                    }
                    else
                    {
                        // Kiểm tra rule
                        DateTime DateStart;
                        DateTime DateEnd;
                        DateStart = (DateTime)infordatetime["DateStart"];
                        DateEnd = (DateTime)infordatetime["DateEnd"];

                        // lấy thông tin ngày
                        Dictionary<string, DateTime?> plandate = new Dictionary<string, DateTime?>();
                        plandate.Add("Monday", null);
                        plandate.Add("Tuesday", null);
                        plandate.Add("Wednesday", null);
                        plandate.Add("Thursday", null);
                        plandate.Add("Friday", null);
                        plandate.Add("Saturday", null);
                        plandate.Add("Sunday", null);
                        string WeekNo = infordatetime["week"].ToString().Trim();
                        for (DateTime i = DateStart; i <= DateEnd; i = i.AddDays(1))
                        {
                            plandate[i.DayOfWeek.ToString()] = i;
                        }
                        int index = 0;
                        int totalsuccess = 0;

                        // Đổi Line
                        DataTable dt_new_line = new DataTable();
                        dt_new_line.Columns.Add("Userid", typeof(String));
                        dt_new_line.Columns.Add("Section2", typeof(String));
                        dt_new_line.Columns.Add("Department2", typeof(String));
                        dt_new_line.Columns.Add("Approved1", typeof(String));
                        dt_new_line.Columns.Add("Approved1b", typeof(String));
                        dt_new_line.Columns.Add("Email1", typeof(String));
                        dt_new_line.Columns.Add("Approved2", typeof(String));
                        dt_new_line.Columns.Add("Approved2b", typeof(String));
                        dt_new_line.Columns.Add("Email2", typeof(String));
                        dt_new_line.Columns.Add("Linename2", typeof(String));

                        int count_doiline = 0;


                        foreach (DataRow row in dt.Rows)
                        {
                            if (index > 0)
                            {

                                try
                                {
                                    string CodeEmp = row[0].ToString().Trim();
                                    //DateTime DateStartInsert = DateStart;
                                    //DateTime DateEndInsert = DateEnd;
                                    string thu2 = row[4].ToString().Trim();
                                    string thu3 = row[5].ToString().Trim();
                                    string thu4 = row[6].ToString().Trim();
                                    string thu5 = row[7].ToString().Trim();
                                    string thu6 = row[8].ToString().Trim();
                                    string thu7 = row[9].ToString().Trim();
                                    string ChuNhat = row[10].ToString().Trim();
                                    string userid = userlogin;
                                    string Section = row[13].ToString().Trim();
                                    string WeekNoInsert = WeekNo;
                                    string LineName = row[12].ToString().Trim();
                                    string DepartMent = row[14].ToString().Trim();


                                    string queryexcute = "Update [dbo].[PhanCa]" +
                                        $"set [thu2] = '{thu2}'," +
                                        $"[thu3] = '{thu3}'," +
                                        $"[thu4] = '{thu4}'," +
                                        $"[thu5] = '{thu5}'," +
                                        $"[thu6] = '{thu6}'," +
                                        $"[thu7] = '{thu7}'," +
                                        $"[ChuNhat] = '{ChuNhat}'," +
                                        $"[userid] = '{userid}'," +
                                        $"[Section] = '{Section}'," +
                                        $"[WeekNo] = '{WeekNoInsert}'," +
                                        $"[LineName] = '{LineName}'," +
                                        $"[DepartMent] = '{DepartMent}'," +
                                        $"[approve_level1] = 0," +
                                        $"[approve_level2] = 0," +
                                        $"[userpheduyet1] = Null," +
                                        $"[userpheduyet2] = Null," +
                                        $"[TimeUpdate] = getdate()" +
                                        $"where DateStart = '{DateStart.ToString("yyyy-MM-dd")}' and DateEnd = '{DateEnd.ToString("yyyy-MM-dd")}' and CodeEmp = '{CodeEmp}' and Flag_del <> 2";

                                    int rs = Db_connect.querynonquery(queryexcute);
                                    if (rs > 0)
                                    {
                                        totalsuccess++;
                                    }

                                    DataTable dt_check_doitenline = Db_connect.StoreFillDS("HR_check_danhsach_doiline", System.Data.CommandType.StoredProcedure, CodeEmp, LineName);
                                    if (dt_check_doitenline.Rows[0][0].ToString() == "1")
                                    {
                                        //Userid,Section,Department,Approved1,Approved1b,Email1,Approved2,Approved2b,Email2,Linename
                                        string _bophan = dt_check_doitenline.Rows[0][1].ToString().Trim();
                                        string _phongban = dt_check_doitenline.Rows[0][2].ToString().Trim();
                                        string _pheduyet1 = dt_check_doitenline.Rows[0][3].ToString().Trim();
                                        string _pheduyet1b = dt_check_doitenline.Rows[0][4].ToString().Trim();
                                        string _email1 = dt_check_doitenline.Rows[0][5].ToString().Trim();
                                        string _pheduyet2 = dt_check_doitenline.Rows[0][6].ToString().Trim();
                                        string _pheduyet2b = dt_check_doitenline.Rows[0][7].ToString().Trim();
                                        string _email2 = dt_check_doitenline.Rows[0][8].ToString().Trim();
                                        dt_new_line.Rows.Add(CodeEmp, _bophan, _phongban, _pheduyet1, _pheduyet1b, _email1, _pheduyet2, _pheduyet2b, _email2, LineName);
                                    }


                                }
                                catch (Exception ex)
                                {

                                    ListError.Add(row[0].ToString().Trim() + ": " + $"{ex.Message}");
                                }


                            }
                            index++;
                        }
                        //cap nhat doi ten line
                        for (int k = 0; k < dt_new_line.Rows.Count; k++)
                        {
                            try
                            {
                                string manhanvien_ = dt_new_line.Rows[k][0].ToString();
                                string bophan_ = dt_new_line.Rows[k][1].ToString();
                                string phongban_ = dt_new_line.Rows[k][2].ToString();

                                string pheduyet1_ = dt_new_line.Rows[k][3].ToString();
                                string pheduyet1b_ = dt_new_line.Rows[k][4].ToString();
                                string email1_ = dt_new_line.Rows[k][5].ToString();

                                string pheduyet2_ = dt_new_line.Rows[k][6].ToString();
                                string pheduyet2b_ = dt_new_line.Rows[k][7].ToString();
                                string email2_ = dt_new_line.Rows[k][8].ToString();

                                string tenlinemoi = dt_new_line.Rows[k][9].ToString();

                                DataTable dt_update_doitenline = Db_connect.StoreFillDS("HR_update_doiline", System.Data.CommandType.StoredProcedure, manhanvien_, bophan_, phongban_, pheduyet1_, pheduyet1b_, email1_, pheduyet2_, pheduyet2b_, email2_, tenlinemoi);
                                if (dt_update_doitenline.Rows[0][0].ToString() == "1")
                                {
                                    count_doiline = count_doiline + 1;
                                }
                            }
                            catch (Exception ex)
                            {

                                continue;
                            }

                          
                        }



                        if (ListError.Count > 0)
                        {
                            Digital_Common.SendDataToClient(ListError, Server, Response, "Thông tin lỗi");
                        }
                        string message = $"Đã cập nhật{totalsuccess} dữ liệu phân ca. Có {count_doiline} đổi line";
                        string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
                    }
                }
            }
            catch (Exception ex)
            {
                string message = ex.Message;
                string script = $"alert('{HttpUtility.JavaScriptStringEncode(message)}');";
                ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
            }
        }


        protected void btn_update_Click(object sender, EventArgs e)
        {
            if (fileUpload_Shift.HasFile && Path.GetExtension(fileUpload_Shift.FileName).Equals(".xlsx", StringComparison.OrdinalIgnoreCase))
            {
                string filePath = Server.MapPath("~/UploadsMasterApprove/") + DateTime.Now.ToString("dd_MM_yyyy_HH_mm_ss") + fileUpload_Shift.FileName;
                fileUpload_Shift.SaveAs(filePath);
                ReadDataCsvUpdate(filePath);
                File.Delete(filePath);
            }
        }
    }
}
