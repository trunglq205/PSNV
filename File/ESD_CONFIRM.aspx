<%@ Page Title="" Language="C#" MasterPageFile="~/Cell_MG_master.Master" AutoEventWireup="true" CodeBehind="ESD_CONFIRM.aspx.cs" Inherits="CELL_MANAGEMENT.ESD_CONFIRM" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <!-- overlayScrollbars -->
    <link rel="stylesheet" href="plugins/overlayScrollbars/css/OverlayScrollbars.min.css">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="plugins/fontawesome-free/css/all.min.css">
    <!-- Ionicons -->
    <link rel="stylesheet" href="https://code.ionicframework.com/ionicons/2.0.1/css/ionicons.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap-multiselect/0.9.13/css/bootstrap-multiselect.css">

    <style>
        .none { display: none; }

        /* select2 tu dat width theo pixel luc khoi tao -> cac o filter rong hep
           khong deu nhau du cung co lop col. Ep ve 100% cua cot chua no. */
        .select2-container { width: 100% !important; }
        .select2-container--default .select2-selection--single { height: 38px; }
        .select2-container--default .select2-selection--single .select2-selection__rendered { line-height: 36px; }
        .select2-container--default .select2-selection--multiple { min-height: 38px; }

        .tile-title { font-size: 20px; margin-bottom: 10px; }

        /* Cot "Loai NG" cho de doc */
        .table td.loai-ng { font-weight: 600; }
    </style>

    <script src="plugins/jquery/jquery.min.js"></script>
    <link href="plugins/toastr/toastr.css" rel="stylesheet" />
    <link href="plugins/toastr/toastr.min.css" rel="stylesheet" />
    <script src="plugins/toastr/toastr.min.js"></script>

    <!-- Content Header (Page header) -->
    <div class="content-header">
        <div class="container-fluid">

            <%-- Hang 1: tieu de + breadcrumb. Tach rieng de khong an cho cua hang filter. --%>
            <div class="row mb-2">
                <div class="col-sm-6">
                    <h1 class="m-0">ESD REPORT</h1>
                </div>
                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-right">
                        <li class="breadcrumb-item"><a href="#">Trang chủ</a></li>
                        <li class="breadcrumb-item active">ESD Dashboard</li>
                    </ol>
                </div>
            </div>

            <%-- Hang 2: filter. Tong cot = 4 + 3 + 3 + 2 = 12.
                 Ban cu cong lai thanh 16 nen nut Inquiry bi day xuong dong duoi.
                 align-items-end keo nut ngang day voi cac o input. --%>
            <div class="row align-items-end">

                <div class="col-lg-4 col-md-6 col-12 mb-2">
                    <label class="mb-1">Select Shift</label>
                    <asp:ListBox ID="ddlShift" CssClass="form-control select2" runat="server"
                                 SelectionMode="Multiple" Style="width: 100%">
                        <asp:ListItem Text="2.1 6-14h" Value="2.1" />
                        <asp:ListItem Text="2.1S 6-14h" Value="2.1S" />
                        <asp:ListItem Text="2.2 14-22h" Value="2.2" />
                        <asp:ListItem Text="2.2S 14-22h" Value="2.2S" />
                        <asp:ListItem Text="2.3 22-6h" Value="2.3" />
                        <asp:ListItem Text="2.3S 22-6h" Value="2.3S" />
                        <asp:ListItem Text="2.4 8-17h30" Value="2.4" Selected="True" />
                        <asp:ListItem Text="2.K12A 6-18h" Value="2.K12A" />
                        <asp:ListItem Text="2.K12AS 6-18h" Value="2.K12AS" />
                        <asp:ListItem Text="2.K12B 18-6h" Value="2.K12B" />
                        <asp:ListItem Text="2.K12BS 18-6h" Value="2.K12BS" />
                    </asp:ListBox>
                </div>

                <div class="col-lg-3 col-md-6 col-12 mb-2">
                    <label class="mb-1">Department</label>
                    <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-control select2" Style="width: 100%" />
                </div>

                <div class="col-lg-3 col-md-6 col-12 mb-2">
                    <label class="mb-1">Date <span style="color: red">*</span></label>
                    <input class="form-control" type="date" name="date" required="required" id="dateinput" runat="server" />
                </div>

                <div class="col-lg-2 col-md-6 col-12 mb-2">
                    <asp:Button ID="btnSearch" runat="server" Text="Inquiry"
                                CssClass="btn btn-primary btn-block" OnClick="btnSearch_Click" />
                </div>

            </div>
        </div>
    </div>
    <!-- /.content-header -->

    <section class="content">
        <div class="container-fluid">
            <div class="row">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">DETAIL</h5>
                            <div class="card-tools">
                                <button type="button" class="btn btn-tool" data-card-widget="collapse">
                                    <i class="fas fa-minus"></i>
                                </button>
                                <button type="button" class="btn btn-tool" data-card-widget="remove">
                                    <i class="fas fa-times"></i>
                                </button>
                            </div>
                        </div>
                        <!-- /.card-header -->
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-12">
                                    <div style="text-align: center">
                                        <%-- Tieu de cu "NOT YET CHECK ESD 1ST" chi dung voi 1 trong 4 dien NG.
                                             Store loc FinalResult = 'NG', gom ca nguoi da OK lan 1 nhung thieu lan 2. --%>
                                        <h3 class="tile-title">LIST OF ESD NG:
                                            <asp:Label ID="lbNGperson" runat="server" Text="0"></asp:Label></h3>
                                        <div class="row">
                                            <div class="col-12">
                                                <div class="card">
                                                    <%-- Chieu cao co dinh 300px lam bang lot thom tren man lon.
                                                         calc(...) cho gian theo man hinh, min-height giu san cho laptop nho. --%>
                                                    <div class="card-body table-responsive p-0"
                                                         style="height: calc(100vh - 380px); min-height: 300px;">
                                                        <table class="table table-head-fixed text-nowrap">
                                                            <thead>
                                                                <tr style="color: blue; font-weight: bold">
                                                                    <th>No</th>
                                                                    <th>EmpNo</th>
                                                                    <th>EmpName</th>
                                                                    <th>Position</th>
                                                                    <th>Department</th>
                                                                    <th>IDCard</th>
                                                                    <th>Shift</th>
                                                                    <th>InTime</th>
                                                                    <th>1st Valid</th>
                                                                    <th>1st Check</th>
                                                                    <th>2nd Valid</th>
                                                                    <th>2nd Check</th>
                                                                    <th>Loại NG</th>
                                                                    <th>Command</th>
                                                                </tr>
                                                            </thead>
                                                            <tbody>
                                                                <asp:Repeater runat="server" ID="rptData">
                                                                    <ItemTemplate>
                                                                        <tr>
                                                                            <td><%#Eval("Row") %></td>
                                                                            <td><%#Eval("CodeEmp") %></td>
                                                                            <td><%#Eval("Name") %></td>
                                                                            <td><%#Eval("Position") %></td>
                                                                            <td><%#Eval("Department") %></td>
                                                                            <td><%#Eval("IDCard") %></td>
                                                                            <td><%#Eval("Shift") %></td>
                                                                            <td><%#Eval("InTime") %></td>
                                                                            <td><%#Eval("Valid1st") %></td>
                                                                            <td><%#Eval("FIRSTCHECK") %></td>
                                                                            <td><%#Eval("Valid2nd") %></td>
                                                                            <td><%#Eval("FIRSTCHECKMEALTIME") %></td>
                                                                            <td class="loai-ng"><%#Eval("LoaiNG") %></td>
                                                                            <td>
                                                                                <button type="button" class="open-homeEvents btn btn-primary btn-sm"
                                                                                        data-id='<%#Eval("CodeEmp") %>'
                                                                                        data-toggle="modal" data-target="#exampleModalCenter">
                                                                                    Confirm OK
                                                                                </button>
                                                                            </td>
                                                                        </tr>
                                                                    </ItemTemplate>
                                                                </asp:Repeater>

                                                                <asp:Literal ID="ltrcontent" runat="server"></asp:Literal>

                                                            </tbody>
                                                        </table>
                                                    </div>
                                                    <!-- /.card-body -->
                                                </div>
                                                <!-- /.card -->
                                            </div>
                                        </div>
                                        <!-- /.row -->
                                    </div>
                                </div>
                            </div>
                        </div>
                        <!-- ./card-body -->
                    </div>
                    <!-- /.card -->
                </div>
                <!-- /.col -->
            </div>

            <!-- Modal -->
            <div class="modal fade" id="exampleModalCenter" tabindex="-1" role="dialog" aria-labelledby="exampleModalCenterTitle" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered" role="document">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title" id="exampleModalLongTitle"></h5>
                            <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                        <div class="modal-body">
                            <div class="row">
                                <div class="col-lg-12">
                                    <div class="form-group">
                                        <label>
                                            Reason
                                            <label style="color: red">(*)</label></label>
                                        <asp:DropDownList runat="server" ID="ddlReason" CssClass="form-group select2" onchange="admSelectCheck(this);">
                                            <asp:ListItem Text="--Choose Reason--" Value=""></asp:ListItem>
                                            <asp:ListItem Text="Forget Card" Value="1"></asp:ListItem>
                                            <asp:ListItem Text="Lost Card" Value="2"></asp:ListItem>
                                            <asp:ListItem Text="Absent" Value="3"></asp:ListItem>
                                            <asp:ListItem Text="Other" Value="4"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                    <div id="contentother" class="form-group none">
                                        <label>
                                            Reason Text
                                            <label style="color: red">(*)</label></label>
                                        <asp:TextBox runat="server" ID="txtreasontext" CssClas="form-group" Width="100%"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
                            <asp:Button runat="server" ID="btnSave" CssClass="btn btn-primary" OnClientClick="return check()" OnClick="btnSave_Click" Text="Confirm" />
                        </div>
                    </div>
                </div>
            </div>
            <!-- /.row -->
        </div>
        <!--/. container-fluid -->
    </section>

    <!-- overlayScrollbars -->
    <script src="plugins/overlayScrollbars/js/jquery.overlayScrollbars.min.js"></script>
    <!-- AdminLTE App -->
    <script src="dist/js/adminlte.js"></script>
    <script src="plugins/jquery-mousewheel/jquery.mousewheel.js"></script>
    <script src="plugins/raphael/raphael.min.js"></script>
    <script src="plugins/jquery-mapael/jquery.mapael.min.js"></script>
    <script src="plugins/jquery-mapael/maps/usa_states.min.js"></script>
    <script src="plugins/chart.js/Chart.min.js"></script>
    <script src="dist/js/demo.js"></script>
    <script src="dist/js/pages/dashboard2.js"></script>
    <script src="JsChart/js/plugins/chart.js"></script>
    <!-- Select2 -->
    <script src="plugins/select2/js/select2.full.min.js"></script>

    <asp:HiddenField runat="server" ID="hfCodeEmp" Value="0" ClientIDMode="Static" />

    <!-- Page script -->
    <script>
        $(function () {
            $('.select2').select2();
            $('.select2bs4').select2({ theme: 'bootstrap4' });
        })
    </script>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap-multiselect/0.9.13/js/bootstrap-multiselect.js"></script>

    <script>
        $(document).on("click", ".open-homeEvents", function () {
            var eventId = $(this).data('id');
            var data = { CodeEmp: eventId };

            // Reset form khi mo modal cho record moi
            $('#ContentPlaceHolder1_ddlReason').val('').trigger('change');
            $('#ContentPlaceHolder1_txtreasontext').val('');
            $("#contentother").addClass("none");

            $.ajax({
                type: "POST",
                contentType: "application/json; charset=utf-8",
                url: "ESD_CONFIRM.aspx/GetInfo",
                data: JSON.stringify(data),
                dataType: "json",
                async: true,
                cache: false,
                success: function (data) {
                    var objdata = $.parseJSON(data.d);
                    $('#exampleModalLongTitle').html(objdata['Table'][0][0]);
                    $("#hfCodeEmp").val(objdata['Table'][0][0]);
                },
                error: function (result) {
                    alert("Loi");
                }
            });
        });
    </script>

    <script>
        function admSelectCheck(nameSelect) {
            if (nameSelect) {
                if (nameSelect.value == "4") {
                    $("#contentother").removeClass("none");
                }
                else {
                    $("#contentother").addClass("none");
                }
            }
        }
    </script>

    <script>
        function check() {
            var isValid = true;
            if ($('#select2-ContentPlaceHolder1_ddlReason-container').text().trim() == "--Choose Reason--") {
                toastr.error('Please choose Reason to confirm!!');
                isValid = false;
            } else if ($('#select2-ContentPlaceHolder1_ddlReason-container').text().trim() == "Other") {
                if ($('#ContentPlaceHolder1_txtreasontext').val().trim() == "") {
                    toastr.error('Please enter Reason Text!!');
                    isValid = false;
                } else {
                    isValid = true;
                }
            } else {
                isValid = true;
            }
            return isValid;
        }
    </script>
</asp:Content>
