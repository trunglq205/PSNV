<%@ Page Title="" Language="C#" MasterPageFile="~/Template/CMS.master" AutoEventWireup="true" CodeFile="DebitNote_Edit.aspx.cs" Inherits="Admin_DebitNote_DebitNote_Edit" %>


<%@ Register Assembly="CKEditor.NET" Namespace="CKEditor.NET" TagPrefix="CKEditor" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHead" runat="server">
    <title>DEBITNOTE</title>
    <!-- DataTables -->
    <link href="/theme/plugins/datatables/buttons.bootstrap4.min.css" rel="stylesheet" type="text/css" />
    <!-- Responsive datatable examples -->
    <link href="/theme/plugins/datatables/responsive.bootstrap4.min.css" rel="stylesheet" type="text/css" />
    <link href="/theme/plugins/select2/select2.min.css" rel="stylesheet" type="text/css" />
    <link href="/theme/plugins/daterangepicker/daterangepicker.css" rel="stylesheet" />
    <link href="/theme/plugins/bootstrap-colorpicker/css/bootstrap-colorpicker.css" rel="stylesheet" type="text/css" />
    <link href="/theme/plugins/timepicker/bootstrap-material-datetimepicker.css" rel="stylesheet">
    <script nonce="f47131c0-8c48-4938-b27a-71b9bf26b824">(function (w, d) { !function (a, e, t, r) { a.zarazData = a.zarazData || {}, a.zarazData.executed = [], a.zaraz = { deferred: [] }, a.zaraz.q = [], a.zaraz._f = function (e) { return function () { var t = Array.prototype.slice.call(arguments); a.zaraz.q.push({ m: e, a: t }) } }; for (const e of ["track", "set", "ecommerce", "debug"]) a.zaraz[e] = a.zaraz._f(e); a.zaraz.init = () => { var t = e.getElementsByTagName(r)[0], z = e.createElement(r), n = e.getElementsByTagName("title")[0]; for (n && (a.zarazData.t = e.getElementsByTagName("title")[0].text), a.zarazData.x = Math.random(), a.zarazData.w = a.screen.width, a.zarazData.h = a.screen.height, a.zarazData.j = a.innerHeight, a.zarazData.e = a.innerWidth, a.zarazData.l = a.location.href, a.zarazData.r = e.referrer, a.zarazData.k = a.screen.colorDepth, a.zarazData.n = e.characterSet, a.zarazData.o = (new Date).getTimezoneOffset(), a.zarazData.q = []; a.zaraz.q.length;) { const e = a.zaraz.q.shift(); a.zarazData.q.push(e) } z.defer = !0; for (const e of [localStorage, sessionStorage]) Object.keys(e || {}).filter((a => a.startsWith("_zaraz_"))).forEach((t => { try { a.zarazData["z_" + t.slice(7)] = JSON.parse(e.getItem(t)) } catch{ a.zarazData["z_" + t.slice(7)] = e.getItem(t) } })); z.referrerPolicy = "origin", z.src = "/cdn-cgi/zaraz/s.js?z=" + btoa(encodeURIComponent(JSON.stringify(a.zarazData))), t.parentNode.insertBefore(z, t) }, ["complete", "interactive"].includes(e.readyState) ? zaraz.init() : a.addEventListener("DOMContentLoaded", zaraz.init) }(w, d, 0, "script"); })(window, document);</script>

    <style>
        .height1 {
            height: 35px !important;
        }

        .table {
            height: 10em;
        }

        table {
            display: flex;
            flex-flow: column;
            height: 100%;
            width: 100%;
        }

            table thead {
                /* head takes the height it requires, 
    and it's not scaled when table is resized */
                flex: 0 0 auto;
                width: calc(100% - 0.9em);
            }

            table tbody {
                /* body takes all the remaining available space */
                flex: 1 1 auto;
                display: block;
                overflow-y: scroll;
            }

                table tbody tr {
                    width: 100%;
                }

                table thead, table tbody tr {
                    display: table;
                    table-layout: fixed;
                }

        .table th {
            position: sticky;
            top: 0;
            z-index: 1;
            border: 0px;
            background: #eee;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolderBody" runat="server">
    <form runat="server" id="frm1" class="form-parsley">
        <div class="container-fluid">
            <!-- Page-Title -->
            <div class="row">
                <div class="col-sm-12">
                    <div class="page-title-box">
                        <div class="float-right">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item active"><a>Information </a></li>
                                <li class="breadcrumb-item"><a href="/Admin/DebitNote/DebitNote_List.aspx">Manage DebitNote</a></li>
                                <li class="breadcrumb-item"><a href="/">Home</a></li>
                            </ol>
                        </div>
                        <h4 class="page-title">Information </h4>
                    </div>
                    <!--end page-title-box-->
                </div>

                <!--end col-->
            </div>
            <!-- end page title end breadcrumb -->
            <asp:ScriptManager runat="server" ID="src"></asp:ScriptManager>
            <asp:UpdatePanel runat="server" ID="up">
                <ContentTemplate>
                    <div class="row">
                        <div class="col-lg-12">
                            <div class="card">
                                <div class="card-body">
                                    <div class="row" runat="server" id="success" visible="false">
                                        <div class="col-lg-6  col-xs-6 mb-4">
                                            <h2>DebitNote NO:
                                                <asp:Label runat="server" ID="lblDebitNo"></asp:Label></h2>
                                        </div>
                                        <div class="col-lg-6  col-xs-6 mb-4 right ">
                                            <a onclick="myFunction()"><span class="btn btn-gradient-secondary">
                                                <i class="fa fa-print" style="color: white"></i>&nbsp;  Printview
                                            </span></a>
                                            <a href="DebitNote_List.aspx"><span class="btn btn-gradient-danger">Back
                                            </span></a>
                                            <asp:Button ID="btnClear" OnClick="btnClear_Click" UseSubmitBehavior="false" runat="server" ClientIDMode="Static" Text="Clear Data" CssClass="btn btn-gradient-danger waves-effect m-l-5 none"></asp:Button>

                                        </div>


                                    </div>
                                    <div class="row">
                                        <div class="col-lg-6">


                                            <asp:TextBox ID="txtCopied" runat="server" TextMode="MultiLine" AutoPostBack="true"
                                                OnTextChanged="PasteToGridView" ClientIDMode="Static" CssClass="form-control height1" placeholder="Content Excel" />
                                            <br />
                                            <%--   <asp:GridView ID="GridView1" runat="server" AutoGenerateColumns="false" CssClass="table table-striped table-bordered dt-responsive nowrap" Style="border-collapse: collapse; border-spacing: 0; width: 100%;">

                                                <Columns>
                                                    <asp:BoundField DataField="Id" HeaderText="Part Code/Desc" ItemStyle-Width="30" />
                                                    <asp:BoundField DataField="Name" HeaderText="Part Name" ItemStyle-Width="150" />
                                                    <asp:BoundField DataField="UnitPrice" HeaderText="UnitPrice" ItemStyle-Width="150" />
                                                    <asp:BoundField DataField="Quantity" HeaderText="Quantity" ItemStyle-Width="150" />
                                                    <asp:BoundField DataField="Total" HeaderText="Total" ItemStyle-Width="150" />
                                                </Columns>
                                            </asp:GridView>--%>
                                            <table class="table table-striped table-bordered dt-responsive nowrap table-scroll" style="border-collapse: collapse; border-spacing: 0; width: 100%; height: 500px; overflow: auto;">
                                                <thead>
                                                    <tr>
                                                        <th>Part Code/Desc</th>
                                                        <th>Part Name</th>
                                                        <th>UnitPrice</th>
                                                        <th>Quantity</th>
                                                        <th>Total</th>

                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <asp:Repeater runat="server" ID="rptOrderDetail">
                                                        <ItemTemplate>
                                                            <tr>
                                                                <td><%#Eval("partcode") %>

                                                                    <asp:Literal runat="server" ID="lblId" Text='<%#Eval("partcode") %>' Visible="false"></asp:Literal>
                                                                    <asp:Literal runat="server" ID="lblName" Text='<%#Eval("partname") %>' Visible="false"></asp:Literal>
                                                                    <asp:Literal runat="server" ID="lblUnitPrice" Text='<%#Eval("UnitPrice") %>' Visible="false"></asp:Literal>
                                                                    <asp:Literal runat="server" ID="lblQuantity" Text='<%#Eval("Quantity") %>' Visible="false"></asp:Literal>
                                                                    <asp:Literal runat="server" ID="lblTotal" Text='<%#Eval("Total") %>' Visible="false"></asp:Literal>

                                                                </td>
                                                                <td><%#Eval("partname") %></td>
                                                                <td><%#Eval("UnitPrice") %></td>
                                                                <td><%#Eval("Quantity") %></td>
                                                                <td><%#Eval("Total") %></td>
                                                            </tr>
                                                        </ItemTemplate>
                                                    </asp:Repeater>
                                                </tbody>
                                            </table>



                                        </div>

                                        <div class="col-lg-6">
                                            <div class="row">
                                                <div class="col-lg-6">
                                                    <div class="form-group">
                                                        <label>Date</label>

                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtDate" ClientIDMode="Static" CssClass="form-control" name="birthday" />
                                                            <div class="input-group-append">
                                                                <span class="input-group-text"><i class="dripicons-calendar"></i></span>
                                                            </div>
                                                        </div>

                                                    </div>
                                                    <div class="form-group" runat="server" visible="false" id="other">
                                                        <label>Due Date</label>
                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtDatedue" ClientIDMode="Static" CssClass="form-control" name="birthday" />
                                                            <div class="input-group-append">
                                                                <span class="input-group-text"><i class="dripicons-calendar"></i></span>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <div class="form-group">
                                                        <label>Plant <span class="red">*</span></label>

                                                        <div class="row">
                                                            <div class="col-lg-4">
                                                                <div class="input-group">
                                                                    <asp:DropDownList runat="server" ID="ddlPlant" CssClass="form-control select2" data-parsley-required="true" data-parsley-allselected="true" data-parsley-required-message="Haven't selected a Plant" AutoPostBack="true" OnSelectedIndexChanged="ddlPlant_SelectedIndexChanged">
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>
                                                            <div class="col-lg-8">
                                                                <div class="input-group">
                                                                    <asp:TextBox runat="server" ID="txtPlantDes" ClientIDMode="Static" CssClass="form-control" />
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">
                                                        <label>Vendor<span class="red">*</span></label>

                                                        <div class="row">
                                                            <div class="col-lg-4">
                                                                <div class="input-group">
                                                                    <asp:DropDownList runat="server" ID="ddlVendor" CssClass="form-control select2" data-parsley-required="true" data-parsley-allselected="true" data-parsley-required-message="Haven't selected a Vendor" AutoPostBack="true" OnSelectedIndexChanged="ddlVendor_SelectedIndexChanged">
                                                                    </asp:DropDownList>

                                                                </div>
                                                            </div>
                                                            <div class="col-lg-8">
                                                                <div class="input-group">
                                                                    <asp:TextBox runat="server" ID="txtVendorDesc" ClientIDMode="Static" CssClass="form-control" />
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">

                                                        <div class="row">
                                                            <div class="col-lg-4">
                                                            </div>
                                                            <div class="col-lg-8">
                                                                <div class="input-group">
                                                                    <asp:TextBox runat="server" ID="txtVendorAddress" ClientIDMode="Static" CssClass="form-control" />
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="col-lg-6">
                                                    <div class="form-group">

                                                        <label>Prepare by<span class="red">*</span></label>
                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtprepare" ClientIDMode="Static" CssClass="form-control"></asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">
                                                        <label>Section <span class="red">*</span></label>
                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtSection" ClientIDMode="Static" CssClass="form-control"></asp:TextBox>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">
                                                        <label>GM <span class="red">*</span></label>
                                                        <div class="input-group">
                                                            <asp:DropDownList runat="server" ID="ddlGM" CssClass="form-control select2" data-parsley-required="true" data-parsley-allselected="true" data-parsley-required-message="Haven't selected a GM">
                                                                <asp:ListItem Text="-Select-" Value=""></asp:ListItem>
                                                                <asp:ListItem Text="Yamazato Kazutoshi" Value="1"></asp:ListItem>
                                                                <asp:ListItem Text="Hashizume Kesaaki" Value="2"></asp:ListItem>
                                                                <asp:ListItem Text="Le Duc Huan" Value="3"></asp:ListItem>
                                                            </asp:DropDownList>
                                                        </div>
                                                    </div>
                                                    <div class="form-group">
                                                        <label>Attention</label>
                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtAttention" ClientIDMode="Static" CssClass="form-control" />
                                                        </div>

                                                    </div>
                                                </div>
                                                <div class="col-lg-12">
                                                    <div class="form-group">
                                                        <label>Description</label>
                                                        <div class="input-group">
                                                            <asp:TextBox runat="server" ID="txtDes" ClientIDMode="Static" CssClass="form-control" />
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="col-lg-12">
                                                    <div class="form-group">
                                                        <label>Bank<span class="red">*</span></label>

                                                        <div class="row">
                                                            <div class="col-lg-6">
                                                                <div class="input-group">
                                                                    <asp:DropDownList runat="server" ID="ddlBank" CssClass="form-control select2" data-parsley-required="true" data-parsley-allselected="true" data-parsley-required-message="Haven't selected a Bank" AutoPostBack="true" OnSelectedIndexChanged="ddlBank_SelectedIndexChanged">
                                                                    </asp:DropDownList>

                                                                </div>
                                                            </div>
                                                            <div class="col-lg-6">
                                                                <div class="input-group">
                                                                    <asp:TextBox runat="server" ID="txtBank" ClientIDMode="Static" CssClass="form-control" />
                                                                </div>
                                                            </div>
                                                        </div>

                                                    </div>
                                                </div>
                                                <div class="col-lg-12 mt-5" runat="server" id="rdoOption" visible="false" style="margin: 35px;">

                                                    <div class="row">
                                                        <div class="col-lg-6">
                                                            <div class="form-group">
                                                                <div class="checkbox checkbox-success">
                                                                    <asp:CheckBox runat="server" ID="ckcost" ClientIDMode="Static" Text="Issue for cost, other" AutoPostBack="true" OnCheckedChanged="ckcost_Clicked" />

                                                                </div>
                                                            </div>
                                                        </div>
                                                        <div class="col-lg-6">
                                                            <div class="form-group">
                                                                <div class="checkbox checkbox-success">
                                                                    <asp:CheckBox runat="server" ID="ckinternal" ClientIDMode="Static" Text="Issue for Internal Pana" AutoPostBack="true" OnCheckedChanged="ckinternal_Clicked" />

                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="col-lg-12">
                                                    <div class="form-group" runat="server" id="btn">
                                                        <asp:Button runat="server" ID="btnSave" ClientIDMode="Static" OnClick="btnSave_Click" CssClass="btn btn-gradient-primary waves-effect waves-light" Text="Save" />
                                                        <asp:Button ID="btnBack" OnClick="btnBack_Click" UseSubmitBehavior="false" runat="server" ClientIDMode="Static" Text="Back" CssClass="btn btn-gradient-danger waves-effect m-l-5"></asp:Button>
                                                    </div>
                                                    <div class="form-group">
                                                        <asp:Label runat="server" ID="lblMessage" CssClass="msg-sc-edit" ClientIDMode="Static" Visible="false"></asp:Label>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!--end form-group-->

                                    <!--end form-->
                                </div>
                                <!--end card-body-->
                            </div>
                        </div>
                    </div>
                    <asp:HiddenField runat="server" ID="hdfvalueck" Value="0" />
                    <asp:HiddenField runat="server" ID="hdfsection" Value="" />

                </ContentTemplate>
            </asp:UpdatePanel>
            <!-- container -->
        </div>
        <!--  Modal content for the above example -->
    </form>
    <!-- /.modal -->

</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="ContentPlaceBottom" runat="server">


    <script>
        $(document).on('click', 'input[type="checkbox"]', function () {

            $('input[type="checkbox"]').not(this).prop('checked', false);
        });

        $(window).on('load', function () {
            setTimeout(function () { $('#spinner').fadeOut(); }, 200);
        })
        function Init() {
            $("#ckcost").addClass("custom-control-input");
            $("#ckinternal").addClass("custom-control-input");
            setTimeout(function () { $('#lblMessage').fadeOut(); }, 5000);
            if (typeof (Sys) !== 'undefined') {
                var parameter = Sys.WebForms.PageRequestManager.getInstance();
                parameter.add_endRequest(function () {
                    setTimeout(function () { $('#lblMessage').fadeOut(); }, 2000);
                });
            }
        }
        $(document).ready(function () {
            SetDatePicker();
            $(".select2").select2({
                width: '100%'
            });
            $("input:radio").attr("checked", false);
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            if (prm != null) {
                prm.add_endRequest(function (sender, e) {
                    $(function () {
                        $(".select2").select2();
                    });
                    SetDatePicker();
                });
            }

            Init();
            function SetDatePicker() {
                $('#txtDatedue').daterangepicker({
                    autoUpdateInput: false,
                    singleDatePicker: true,
                    showDropdowns: true,
                    locale: {
                        format: 'DD/MM/YYYY',
                    },
                }, function (start, end, label) {
                    $('#txtDatedue').val(start.format('DD/MM/YYYY'));
                });
                $('#txtDate').daterangepicker({
                    singleDatePicker: true,
                    showDropdowns: true,
                    locale: {
                        format: 'DD/MM/YYYY',
                    },
                }, function (start, end, label) {

                });
            }
        });
    </script>
    <script type="text/javascript">
        window.onload = function () {
            document.getElementById("<%=txtCopied.ClientID %>").onpaste = function () {
                var txt = this;
                setTimeout(function () {
                    __doPostBack(txt.name, '');
                }, 10);
            }
        };
    </script>

    <!-- Buttons examples -->

    <script src=" /theme/plugins/select2/select2.min.js"></script>

    <!-- Parsley js -->
    <script src="/theme/plugins/parsleyjs/parsley.min.js"></script>
    <script src="/theme/assets/pages/jquery.validation.init.js"></script>

    <!----date---->
    <script src="/theme/plugins/moment/moment.js"></script>
    <script src="/theme/plugins/bootstrap-maxlength/bootstrap-maxlength.min.js"></script>
    <script src="/theme/plugins/daterangepicker/daterangepicker.js"></script>
    <script src="/theme/plugins/bootstrap-colorpicker/js/bootstrap-colorpicker.min.js"></script>
    <script src="/theme/plugins/timepicker/bootstrap-material-datetimepicker.js"></script>
    <script src="/theme/plugins/bootstrap-touchspin/js/jquery.bootstrap-touchspin.min.js"></script>
    <%--<script src="../../theme/assets/pages/jquery.forms-advanced.js"></script>--%>

    <!--Wysiwig js-->
    <script src="/theme/plugins/tinymce/tinymce.min.js"></script>
    <script src="/theme/assets/pages/jquery.form-editor.init.js"></script>
    <!-- App js -->
    <script src="/theme/assets/js/jquery.core.js"></script>
    <script src="../../js/Function.js"></script>
    <script>
        function myFunction() {
            var debitno = $('#<%=lblDebitNo.ClientID%>').html();
           <%-- var section = '<%= Session["Section_ID"].ToString() %>';--%>
            var type = $('#<%=hdfvalueck.ClientID%>').val();
            var section = $('#<%=hdfsection.ClientID%>').val();
            var gm = $("#<%=ddlGM.ClientID %> option:selected").text();
            var url = "/Admin/DebitNote/DebitNo_Download.aspx?DebitNo=" + debitno + "&Section=" + section + "&type=" + type + "&gm=" + gm;
            window.open(url, '_blank');
        }
    </script>

</asp:Content>

