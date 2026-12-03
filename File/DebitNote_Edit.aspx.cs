using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using SystemFrameWork;

public partial class Admin_DebitNote_DebitNote_Edit : System.Web.UI.Page
{
    public string OrderID = string.Empty;
    public string Mode = string.Empty;
    public string ckvalue = "0";
    protected void Page_Load(object sender, EventArgs e)
    {
        hdfsection.Value = Session["Section_ID"] as string;
        if (!string.IsNullOrEmpty(Request["OrderID"]))
            OrderID = Request["OrderID"].ToString();
        if (!string.IsNullOrEmpty(Request["Mode"]))
            Mode = Request["Mode"].ToString();
        if (!IsPostBack)
        {
            Init();
            LoadPlant();
            LoadVendor();
            LoadBank();
            FillInfo();
        }

    }
    protected void FillInfo()
    {
        try
        {
            DataTable dt;
            if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
            {
                dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Order where OrderID=" + OrderID);
            }
            else
            {
                dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Order where OrderID=" + OrderID);
            }
            if (dt.Rows.Count > 0)
            {
                lblDebitNo.Text = dt.Rows[0]["DebitNo"].ToString();
                txtDate.Text = DateTime.Parse(dt.Rows[0]["Date"].ToString()).ToString("dd/MM/yyyy");
                if (Session["Section_ID"].ToString().ToUpper() != "PUS")
                {
                    txtDatedue.Text = string.IsNullOrEmpty(dt.Rows[0]["DueDate"].ToString()) ? "" : DateTime.Parse(dt.Rows[0]["DueDate"].ToString()).ToString("dd/MM/yyyy");
                }
                ddlPlant.SelectedValue = string.IsNullOrEmpty(dt.Rows[0]["plant"].ToString().Trim()) ? "" : Common.GetPlanID(dt.Rows[0]["plant"].ToString().Trim(), Session["Section_ID"].ToString());
                ddlPlant_SelectedIndexChanged(null, null);
                ddlVendor.SelectedValue = string.IsNullOrEmpty(dt.Rows[0]["customerID"].ToString().Trim()) ? "" : Common.GetCustomerID(dt.Rows[0]["customerID"].ToString().Trim(), Session["Section_ID"].ToString());
                ddlVendor_SelectedIndexChanged(null, null);
                txtAttention.Text = string.IsNullOrEmpty(dt.Rows[0]["Attn"].ToString()) ? string.Empty : dt.Rows[0]["Attn"].ToString().Trim();
                txtDes.Text = string.IsNullOrEmpty(dt.Rows[0]["Discription"].ToString()) ? string.Empty : dt.Rows[0]["Discription"].ToString().Trim();
                ddlBank.SelectedValue = string.IsNullOrEmpty(dt.Rows[0]["BankID"].ToString().Trim()) ? "" : Common.GetBankID(dt.Rows[0]["BankID"].ToString().Trim(), Session["Section_ID"].ToString());
                ddlBank_SelectedIndexChanged(null, null);
                Loadrpt();
            }
        }
        catch (Exception ex)
        {

            Log.writeLog("FillInfo", ex.ToString());
        }
    }
    protected void Loadrpt()
    {
        try
        {
            DataTable dt;
            if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
            {
                dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_OrderDetails where OrderID=" + OrderID);
            }
            else
            {
                dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_OrderDetails where OrderID=" + OrderID);
            }
            if (dt.Rows.Count > 0)
            {
                rptOrderDetail.DataSource = dt;
                rptOrderDetail.DataBind();
            }
        }
        catch (Exception ex)
        {

            Log.writeLog("Loadrpt", ex.ToString());
        }
    }
    protected void LoadPlant()
    {
        try
        {
            DataTable dt;
            if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
            {
                dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Plant");
            }
            else
            {
                dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Plant");
            }
            ddlPlant.DataSource = dt;
            ddlPlant.DataValueField = "PlantID";
            ddlPlant.DataTextField = "PlantName";
            ddlPlant.DataBind();
            ddlPlant.Items.Insert(0, new ListItem("-Select-", ""));
        }
        catch (Exception ex)
        {

            Log.writeLog("LoadPlant", ex.ToString());
        }
    }
    protected void LoadVendor()
    {
        try
        {
            DataTable dt;
            if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
            {
                dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Customers");
            }
            else
            {
                dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Customers");
            }
            ddlVendor.DataSource = dt;
            ddlVendor.DataValueField = "CustomerID";
            ddlVendor.DataTextField = "CompanyID";
            ddlVendor.DataBind();
            ddlVendor.Items.Insert(0, new ListItem("-Select-", ""));
        }
        catch (Exception ex)
        {

            Log.writeLog("LoadVendor", ex.ToString());
        }
    }
    protected void LoadBank()
    {
        try
        {
            DataTable dt;
            if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
            {
                dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Bank");
            }
            else
            {
                dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Bank");
            }
            ddlBank.DataSource = dt;
            ddlBank.DataValueField = "BankID";
            ddlBank.DataTextField = "Bankaccount";
            ddlBank.DataBind();
            ddlBank.Items.Insert(0, new ListItem("-Select-", ""));
        }
        catch (Exception ex)
        {

            Log.writeLog("LoadBank", ex.ToString());
        }
    }
    protected void Init()
    {
        if (Mode.ToUpper() == "QUICK")
        {
            success.Visible = true;
            btn.Visible = false;
            rdoOption.Visible = true;
        }



        if (Session["SessionUserID"] != null)
        {
            if (!string.IsNullOrEmpty(Session["Section_ID"].ToString()))
            {
                string Section = Session["Section_ID"].ToString();
                txtSection.Text = Section;
                txtSection.Enabled = false;
                if (Section.ToUpper() != "PUS" && Section.ToUpper() != "COS")
                {
                    other.Visible = true;
                }
            }
            if (!string.IsNullOrEmpty(Common.GetCode(Session["SessionUserID"].ToString())))
            {
                txtprepare.Text = Common.GetCode(Session["SessionUserID"].ToString());
                txtprepare.Enabled = false;
            }

        }
        else
        {
            Response.Redirect("~/Login.aspx", false);
        }
    }
    protected void btnBack_Click(object sender, EventArgs e)
    {
        Response.Redirect("DebitNote_List.aspx", false);
    }


    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            if (Page.IsValid)
            {
                if (Session["SessionUserID"] != null)
                {
                    // AddOder();
                    lblMessage.Text = ("Add a record success!");
                    lblMessage.Visible = true;
                    btn.Visible = false;
                    success.Visible = true;
                    rdoOption.Visible = true;
                    //GET TOP 1
                    DataTable dt;
                    if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
                    {
                        dt = BusinessRulesLocator.Conllection().GetAllList(@"Select TOP 1  * from tbl_Order order by OrderID DESC");

                    }
                    else
                    {
                        dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select TOP 1  * from tbl_Order order by OrderID DESC");
                    }
                    lblDebitNo.Text = dt.Rows[0]["DebitNo"].ToString();
                    // DebitNo = dt.Rows[0]["DebitNo"].ToString();
                    //Response.Redirect("DebitNote_List.aspx?mode=sc", false);
                }
                else
                {
                    Response.Redirect("/Logout.aspx", false);
                }
            }

        }
        catch (Exception ex)
        {
            Log.writeLog("btnSave_Click", ex.ToString());
        }
    }
    protected void btnClear_Click(object sender, EventArgs e)
    {

        try
        {
            if (Page.IsValid)
            {
                if (Session["SessionUserID"] != null)
                {
                    ClearData();
                }
                else
                {
                    Response.Redirect("/Logout.aspx", false);
                }
            }

        }
        catch (Exception ex)
        {
            Log.writeLog("btnSave_Click", ex.ToString());
        }

    }
    protected void ClearData()
    {
        success.Visible = false;
        btn.Visible = true;
        rdoOption.Visible = false;
        lblMessage.Text = "";
        lblMessage.Visible = false;
        txtCopied.Text = null;
        rptOrderDetail.DataSource = null;
        rptOrderDetail.DataBind();
        txtDate.Text = DateTime.Parse(DateTime.Now.ToString()).ToString("dd/MM/yyyy");
        txtDatedue.Text = "";
        ddlPlant.SelectedValue = "";
        txtPlantDes.Text = "";
        ddlGM.SelectedValue = "";
        ddlVendor.SelectedValue = "";
        txtVendorDesc.Text = "";
        txtVendorAddress.Text = "";
        txtAttention.Text = "";
        txtDes.Text = "";
        ddlBank.SelectedValue = "";
        txtBank.Text = "";
    }
    public string customerid, desc, bankid, plant, prepareby, attn, sectionid = string.Empty;
    public DateTime date;
    public DateTime datedue;
    //protected void AddOder()
    //{
    //    try
    //    {


    //        customerid = ddlVendor.SelectedItem.Text;
    //        desc = string.IsNullOrEmpty(txtDes.Text) ? string.Empty : txtDes.Text;
    //        bankid = ddlBank.SelectedItem.Text;
    //        plant = ddlPlant.SelectedItem.Text;
    //        if (!string.IsNullOrEmpty(txtDate.Text))
    //        {
    //            date = DateTime.ParseExact(txtDate.Text, "dd/MM/yyyy", CultureInfo.InvariantCulture);
    //        }
    //        if (!string.IsNullOrEmpty(txtDatedue.Text))
    //        {
    //            datedue = DateTime.ParseExact(txtDatedue.Text, "dd/MM/yyyy", CultureInfo.InvariantCulture);
    //        }
    //        prepareby = string.IsNullOrEmpty(txtprepare.Text) ? string.Empty : txtprepare.Text;
    //        attn = string.IsNullOrEmpty(txtAttention.Text) ? string.Empty : txtAttention.Text;
    //        sectionid = string.IsNullOrEmpty(txtSection.Text) ? string.Empty : txtSection.Text;
    //        BusinessRulesLocator.Conllection().insertOrder(customerid, desc, bankid, date, plant, prepareby, attn, sectionid);
    //        UpdateOrderDetail();
    //        //lblMessage.Text = "Add new a record success!";
    //        //lblMessage.Visible = true;
    //    }
    //    catch (Exception ex)
    //    {

    //        Log.writeLog("AddOrder()", ex.ToString());
    //    }
    //}
    protected void ddlPlant_SelectedIndexChanged(object sender, EventArgs e)
    {
        try
        {
            if (ddlPlant.SelectedValue != "")
            {
                DataTable dt;
                if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
                { dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Plant where PlantID =" + ddlPlant.SelectedValue); }
                else
                {
                    dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Plant where PlantID ='" + ddlPlant.SelectedValue + "'");
                }
                if (dt.Rows.Count > 0)
                {
                    txtPlantDes.Text = string.IsNullOrEmpty(dt.Rows[0]["PlantDesc"].ToString()) ? string.Empty : dt.Rows[0]["PlantDesc"].ToString();
                }
            }

        }
        catch (Exception ex)
        {

            Log.writeLog("ddlPlant_SelectedIndexChanged", ex.ToString());
        }
    }
    protected void ddlVendor_SelectedIndexChanged(object sender, EventArgs e)
    {
        try
        {
            if (ddlVendor.SelectedValue != "")
            {
                DataTable dt;
                if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
                {
                    dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Customers where CustomerID =" + ddlVendor.SelectedValue);
                }
                else
                {
                    dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Customers where CustomerID =" + ddlVendor.SelectedValue);
                }
                if (dt.Rows.Count > 0)
                {
                    txtVendorDesc.Text = string.IsNullOrEmpty(dt.Rows[0]["Desc"].ToString()) ? string.Empty : dt.Rows[0]["Desc"].ToString();
                    txtVendorAddress.Text = string.IsNullOrEmpty(dt.Rows[0]["Address"].ToString()) ? string.Empty : dt.Rows[0]["Address"].ToString();
                }
            }
        }
        catch (Exception ex)
        {

            Log.writeLog("ddlVendor_SelectedIndexChanged", ex.ToString());
        }
    }
    protected void ddlBank_SelectedIndexChanged(object sender, EventArgs e)
    {
        try
        {
            if (ddlBank.SelectedValue != "")
            {
                DataTable dt;
                if (Session["Section_ID"].ToString().ToUpper() == "PUS" || Session["Section_ID"].ToString().ToUpper() == "COS")
                {
                    dt = BusinessRulesLocator.Conllection().GetAllList(@"Select * from tbl_Bank where BankID =" + ddlBank.SelectedValue);
                }
                else
                {
                    dt = BusinessRulesLocator.ConllectionOther().GetAllList(@"Select * from tbl_Bank where BankID =" + ddlBank.SelectedValue);
                }
                if (dt.Rows.Count > 0)
                {
                    txtBank.Text = string.IsNullOrEmpty(dt.Rows[0]["Addbank"].ToString()) ? string.Empty : dt.Rows[0]["Addbank"].ToString();

                }
            }
        }
        catch (Exception ex)
        {

            Log.writeLog("ddlBank_SelectedIndexChanged", ex.ToString());
        }
    }
    protected void PasteToGridView(object sender, EventArgs e)
    {
        try
        {
            DataTable dt = new DataTable();
            dt.Columns.AddRange(new DataColumn[5] { new DataColumn("Id", typeof(string)),
                    new DataColumn("Name", typeof(string)),
                    new DataColumn("UnitPrice",typeof(string)),
        new DataColumn("Quantity",typeof(string)),
        new DataColumn("Total",typeof(string))});

            string copiedContent = Request.Form[txtCopied.UniqueID];
            foreach (string row in copiedContent.Split('\n'))
            {
                if (!string.IsNullOrEmpty(row))
                {
                    dt.Rows.Add();
                    int i = 0;
                    foreach (string cell in row.Split('\t'))
                    {
                        dt.Rows[dt.Rows.Count - 1][i] = cell;
                        i++;
                    }
                }
            }
            rptOrderDetail.DataSource = dt;
            rptOrderDetail.DataBind();
            txtCopied.Text = "";
        }
        catch (Exception ex)
        {

            Log.writeLog("PasteToGridView", ex.ToString());
        }
        // txtCopied.Visible = false;
    }
    protected void UpdateOrderDetail()
    {
        try
        {
            foreach (RepeaterItem item in rptOrderDetail.Items)
            {
                Literal lblId = item.FindControl("lblId") as Literal;
                Literal lblName = item.FindControl("lblName") as Literal;
                Literal lblUnitPrice = item.FindControl("lblUnitPrice") as Literal;
                Literal lblQuantity = item.FindControl("lblQuantity") as Literal;
                Literal lbTotal = item.FindControl("lblTotal") as Literal;
                BusinessRulesLocator.Conllection().insertOrderDetail(
                    string.IsNullOrEmpty(lblId.Text) ? string.Empty : lblId.Text,
                    string.IsNullOrEmpty(lblName.Text) ? string.Empty : lblName.Text,
                    string.IsNullOrEmpty(lblUnitPrice.Text) ? 0 : Convert.ToDouble(lblUnitPrice.Text.Replace(",", "")),
                     string.IsNullOrEmpty(lblQuantity.Text) ? 0 : Convert.ToDouble(lblQuantity.Text.Replace(",", "")),
                      string.IsNullOrEmpty(lbTotal.Text) ? 0 : Convert.ToDouble(lbTotal.Text.Replace(",", ""))
                    );
            }
        }
        catch (Exception ex)
        {

            Log.writeLog("UpdateOrderDetail()", ex.ToString());
        }
    }
    protected void ckcost_Clicked(Object sender, EventArgs e)
    {
        lblMessage.Text = "";
        lblMessage.Visible = false;
        if (ckcost.Checked == true)
        {
            hdfvalueck.Value = "1";

        }
        else if (ckinternal.Checked == true)
        {
            hdfvalueck.Value = "2";

        }
        else
        {
            hdfvalueck.Value = "0";

        }
    }
    protected void ckinternal_Clicked(Object sender, EventArgs e)
    {

        lblMessage.Text = "";
        lblMessage.Visible = false;
        if (ckinternal.Checked == true)
        {
            hdfvalueck.Value = "2";

        }
        else if (ckcost.Checked == true)
        {
            hdfvalueck.Value = "1";

        }
        else
        {
            hdfvalueck.Value = "0";


        }
    }
}