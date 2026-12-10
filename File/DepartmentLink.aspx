<%@ Page Language="C#" MasterPageFile="~/Portal/Master2.master" AutoEventWireup="true"
    CodeFile="DepartmentLink.aspx.cs" Inherits="Portal_DepartmentLink" Title="Department link" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <script language="javascript" type="text/javascript">
        //        function clicktab1() {

        //            var el = document.getElementById("epana-pickuplist-div");
        //            var el2 = document.getElementById("epana-news-div");

        //            if (el.style.display == 'none') {
        //                el.style.display = 'block';
        //                el2.style.display = 'none'; 


        //                var li1 = document.getElementById("epana-pickup");
        //                var li2 = document.getElementById("epana-news");

        //                li2.className = "epana-tab epana-tab-pickup";
        //                li1.className = "epana-tab epana-tab-pickup-stay";
        //            }
        //        }
        //        function clicktab2() {
        //            var el = document.getElementById("epana-pickuplist-div");
        //            var el2 = document.getElementById("epana-news-div");

        //            if (el2.style.display == 'none') {
        //                el2.style.display = "block";
        //                el.style.display = "none";

        //                var li1 = document.getElementById("epana-pickup");
        //                var li2 = document.getElementById("epana-news");

        //                li1.className = "epana-tab epana-tab-pickup";
        //                li2.className = "epana-tab epana-tab-pickup-stay";

        //            }
        //        }

        function seemore() {

            var el = document.getElementById("seemorerpt");
            var el1 = document.getElementById("seemore");

            if (el.style.display == 'none') {
                el.style.display = 'block';
                el1.style.display = 'none';

            }
        }
        function collapse() {

            var el = document.getElementById("seemorerpt");
            var el1 = document.getElementById("seemore");
            if (el.style.display == 'block') {
                el.style.display = 'none';
                el1.style.display = 'block';

            }
        }
        
    </script>
    <li id="Li2" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            Common
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="Table2" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="Ul2" class="items">
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.75.79.11/Citrix/StoreWeb/" target="_blank">PDM</a>
                                                        <div style="padding-left: 10px;">
                                                            <a target="_blank" href="../FileDownload/Regisration Form of PDM.xlsx" style="color: #000066">
                                                                [Register]</a>
                                                        </div>
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>																						
											</tbody>
                                        </table>
                                    </li>
									 <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                      <!--  <a href="http://iweb.mei.co.jp/VNE02/cvnd01/" target="_blank">AP-PDM</a>  -->
							<a href="https://panasonicavf.cloud.teamcenter.com" target="_blank">TCX</a>
                                                        <div style="padding-left: 10px;">
                                                            <a target="_blank" href="#" style="color: #000066">
                                                                [Register]</a>
                                                        </div>
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>																						
											</tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://www.telecom3.kme.mei.co.jp/hpaccess/login.cfm" target="_blank">Kaihatsu
                                                            Navi</a>
                                                        <div style="padding-left: 10px">
                                                            <a target="_blank" href="../FileDownload/Regisration Manual of Kaihatsu Navi.pdf"
                                                                style="color: #000066">[Register]</a>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://iweb.is.jp.panasonic.com/psn-dnavi/SynNavi/d0.cfm" target="_blank">SynNavi</a>
                                                        <div style="padding-left: 10px">
                                                            <a target="_blank" href="../FileDownload/Regisration Manual of SynNavi.pdf" style="color: #000066">
                                                                [Register]</a>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://iweb.is.jp.panasonic.com/scm-navi5/scmnavi/sso_login.lean"
                                                            target="_blank">SCM Navi</a>
                                                        <div style="padding-left: 10px">
                                                            <a target="_blank" href="../FileDownload/Regisration Form of SCMNavi.xlsx" style="color: #000066">
                                                                [Register]</a>
                                                        </div>
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">                                                        
							<a href="http://10.75.8.178:8180/datalizer/Lon.rse" target="_blank">Compass</a>
                                                        <div style="padding-left: 10px">
                                                            <a target="_blank" href="../FileDownload/Regisration Form of COMPASS.xlsx" style="color: #000066">
                                                                [Register]</a>
                                                        </div>
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://gpfinder.jpn.panasonic.com/AppSQUARE/Portal/" target="_blank" rel="noreferrer">GP-Finder</a>
                                                        <div style="padding-left: 10px">
                                                            <a href="../FileDownload/Regisratio Form of GP-Finder.xls" style="color: #000066"
                                                                target="_blank">[Register]</a>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://cift.is.jp.panasonic.com/cift/a2A/" target="_blank">CIFT</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://iweb.is.jp.panasonic.com/newpass/reset/resetpwdapl.cgi" target="_blank">Global
                                                            ID reset Password</a>
                                                    </td>
                                                    
                                                    
                                                    
                                                    
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <%--------%>
                                    
                                    
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    
                                                    
                                                    <td class="title">
                                                        <a href="https://iweb.is.jp.panasonic.com/newpass/chgpwd.cgi " target="_blank">Global
                                                            ID change Password</a>
                                                    </td>
                                                    
                                                    
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    
                                     <%--------%>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <%--- <a href="http://iweb.is.jp.panasonic.com/GITP/top/eng/index.html" target="_blank">GITP</a> --%>
							<a href="https://iweb.is.jp.panasonic.com/pa-gitp-support/index.php/en/pa-gitp/" target="_blank">GITP</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
				<li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://iweb.mei.co.jp/tops_v/ematrix/pdmcom/emxNavigator.jsp" target="_blank">TOPS</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
				<li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://iweb.mei.co.jp/news/product/Login.do" target="_blank">NEWS</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>




                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </li>
    <li id="topmsg" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            Accounting
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="pred_tbl" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="pred-articles" class="items">
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="http://gdt.gov.vn/wps/portal">Tổng Cục Thuế</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://kekhaithue.gdt.gov.vn" target="_blank">Kê Khai Thuế</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://sbv.gov.vn/portal/faces/vi/vim/vipages_trangchu" target="_blank">Check
                                                            tỷ giá </a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://luatvietnam.vn" target="_blank">Update thuế</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://tncnonline.com.vn" target="_blank">Nộp quyết toán thuế</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="http://tncnonline.com.vn">Đăng ký Mã số thuế</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="http://vietcombank.com.vn">Vietcombank</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="http://www.ets.jp.panasonic.com/Citrix/AccessPlatform/auth/login.aspx">
                                                            Citrix XenApp</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
 <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="https://iweb.is.jp.panasonic.com/cont/SOX_web/en/index.html?passo=paidp1">
                                                            SOX</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </li>
    <li id="Li1" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            Purchasing
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="Table1" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="Ul1" class="items">
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="http://dhl.com">DHL</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://ups.com" target="_blank" target="_blank">UPS</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://Fedex.com" target="_blank">FEDEX</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://www.gpscm.mei.co.jp/prtl/QZZZ000A.do" target="_blank">Global Procurement
                                                            Portal Site</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://thaison.vn" target="_blank">ECUS thaison.vn </a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </li>	

    <!--Contract--->
    <li id="Li5" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            Contract
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="Table5" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="Ul5" class="items">
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a target="_blank" href="https://iweb.is.jp.panasonic.com/opalg/a2A/">CCPC</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://iweb.is.jp.panasonic.com/NeoPM2022" target="_blank" target="_blank">Neo PM</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li> 
				    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://psbox.gpscm.jp.panasonic.com:8001/cmwn01/" target="_blank" target="_blank">P's box system</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
				    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://iweb.is.jp.panasonic.com/neopsbox/pa1ahx/" target="_blank" target="_blank">SC-Trio system</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>                                    
                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
     </li>		

    <li id="Li3" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            ISG
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="Table3" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="Ul3" class="items">

                                    
									
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="../Administrator/RegisterClass.aspx" target="_blank">Register Email Class</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="../Administrator/CPanelIT.aspx" target="_blank">Access log</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/ProductionResult/display/tracking2.aspx" target="_blank">
                                                            Traceability</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="../Traceability/Login.aspx" target="_blank">PSNV Traceability system</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/SIRIM/Administrator/sirimv2.aspx" target="_blank">SPS -
                                                            System</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/Pcinventory/Administrator/PCInventoryCPannel.aspx" target="_blank">
                                                            PC Inventory</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/Administrator/ProductionPC.aspx" target="_blank">Production
                                                            PC</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/Administrator/UploadItem.aspx" target="_blank">Upload Item</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
				    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="https://csm2.serviceaide.com/NimsoftServiceDesk/servicedesk/sso/itmaas" target="_blank">ITmaas</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://ridmv2.intra.panasonic.com.sg/dashboard" target="_blank">R-IDM</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
					<li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://iweb.is.jp.panasonic.com/itam/cvua01/html" target="_blank">ITAM</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
				<!--
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="#" target="_blank">MRO</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>	
				-->


                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </li>
    <li id="Li4" class="gadget style-normalinfo">
        <div class="gadget_head">
            <table class="gadget_head">
                <tbody>
                    <tr>
                        <th class="title">
                            Production
                        </th>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="gadget_content">
            <div class="content">
                <table id="Table4" class="content">
                    <tbody>
                        <tr>
                            <td class="message">
                                <ul id="Ul4" class="items">
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="LinkWeightcheck.aspx" target="_blank">Link Down WeightCheck</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/ProductionResult/Display/IP_Line.aspx" target="_blank">
                                                            IP ALL LINE</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <a href="http://10.92.184.24/Portal/LinkAdndroid.aspx" target="_blank">Download App
                                                            Android</a>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <asp:LinkButton ID="LinkButton1" runat="server" OnClick="LinkButton1_Click">Traceability</asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                    <li class="item">
                                        <table class="head">
                                            <tbody>
                                                <tr>
                                                    <td class="pubDateShort">
                                                    </td>
                                                    <td class="title">
                                                        <asp:LinkButton ID="LinkButton2" runat="server" OnClick="LinkButton2_Click">Test Screen</asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </li>
                                </ul>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </li>
</asp:Content>
