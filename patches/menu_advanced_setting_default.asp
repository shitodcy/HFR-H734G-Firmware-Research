<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN"
	"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html>
<head>
<title></title>
<meta http-equiv="Content-Type" content="text/html; charset=euc-kr"> 
<meta http-equiv="Content-Script-Type" content="text/javascript" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Cache-control" content="no-cache" />
<meta http-equiv="X-UA-Compatible" content="IE=8" />
<link rel="stylesheet" type="text/css" href="topnav.css">
<script type="text/javascript" src="/js/jquery-1.9.0.min.js"></script>
<title></title>
<script type="text/javascript">
	var LoginUser = "unknown";

	var LoginUserTmp = document.cookie;
	if(LoginUserTmp.indexOf("<%write(getIndex2("MIB_SUPER_NAME")); %>") != -1) {
		LoginUser = "admin";
	} else if(LoginUserTmp.indexOf("<% write(getIndex2("MIB_USER_NAME")); %>") != -1) {
		LoginUser = "user";
	}


var urlArray = window.top.location.href.split('/');
var port = urlArray[2].split(':');
if(urlArray[3] != "home.asp"){
	location.href = urlArray[0]+'//'+urlArray[2]+"/home.asp";
}

function TreeMenu(objEv, treeid)
{
	var treecateid = document.getElementById(treeid);

	var e = document.getElementById("mtree");

	var submenus = e.getElementsByTagName("ul");
	for(var i=0; i<submenus.length; i++) {
		var str = submenus[i].getAttribute("id");
		if(str != null && str.indexOf("tree_sub") >= 0 ) {
			if(submenus[i] != treecateid)
				submenus[i].style.display = 'none'; 
		}
	}

	var tree_img = e.getElementsByTagName("img");
	for( var i=0; i<tree_img.length; i++) {
		if(tree_img[i].src != null && tree_img[i].src.indexOf("nolines_minus.gif") >= 0) {
			if(tree_img[i] != objEv)
				tree_img[i].src = '/img/basic/nolines_plus.gif';
		}
	}
	objEv = objEv.childNodes.item(0);
	if(treecateid.style.display == 'none') {
		treecateid.style.display = 'block';
		objEv.src = '/img/basic/nolines_minus.gif'; 
	} else{
		treecateid.style.display = 'none';
		objEv.src = '/img/basic/nolines_plus.gif'; 
	}
}


</script>

<script type="text/javascript">
	$(document).bind("contextmenu", function(e) {
		return false;
	});
	$(document).ready(function() {
		if(LoginUser == "user"){
			$(".admin").hide();
			if( port[1] == null || port[1] == undefined ){
				$(".admin_wan").hide();
			} else {
				if ( port[1].indexOf("808") == -1 ) {
					$(".admin_wan").hide();
				}
			}

			if ( <%is_user_n_default_pw();%> ) {
				var e = document.getElementById("mtree");
				var tree_img = e.getElementsByTagName("img");
				var sBtn = $("ul > li");
				sBtn.find("a").removeClass("active");
				$("#password").addClass("active");
				TreeMenu(tree_img[7].parentNode,'tree_sub_7');
			}

		}
	});
	$(function(){
		var sBtn = $("ul > li");
		sBtn.find("a").click(function(){
			sBtn.find("a").removeClass("active");
			$(this).parent().find("a").addClass("active");
		});
	});
</script>

</head>


<body style="margin:0;background-color:#fff;"> 
	<div id="mtree">
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("network"); %> <% getLang("management"); %></a></li>
		<ul id="tree_sub" style="display:none">
			<li><a href="netinfo.asp" target="view" onfocus="blur();"><% getLang("internet"); %> <% getLang("connection_info"); %></a></li>
			<li><a href="dhcptbl.asp" target="view" onfocus="blur();">DHCP <% getLang("assignment_info"); %></a></li>
			<li><a href="access_stainfo.asp" target="view" onfocus="blur();"><% getLang("access2"); %> <% getLang("client"); %> <% getLang("info"); %></a></li>
			<li><a href="tcpipwan.asp" target="view" onfocus="blur();"><% getLang("internet"); %> <% getLang("connection_setting"); %></a></li>
			<li><a href="tcpiplan.asp" target="view" onfocus="blur();">LAN <% getLang("connection_setting"); %></a></li>

			<li><a href="port_setup.asp" target="view" onfocus="blur();"><% getLang("port_link"); %> <% getLang("config"); %></a></li>

			<li><a href="opmode.asp" target="view" onfocus="blur();"><% getLang("manage"); %> <% getLang("mode"); %> <% getLang("select"); %></a></li>

			<li><a href="ipv6.asp" target="view" onfocus="blur();">IPv6</a></li>
 
		</ul>
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_1');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("wireless_lan"); %> <% getLang("management"); %> [5GHz]</a></li>
		<ul id="tree_sub_1" style="display:none">
			<li><a href="wlbasic5g.asp" target="view" onfocus="blur();"><% getLang("basic_setting"); %></a></li>
			<li><a href="wlmultipleap5g.asp" target="view" onfocus="blur();">MSSID</a></li>
			<li><a href="wlbandwidth5g.asp" target="view" onfocus="blur();"><% getLang("bandwidth"); %> <% getLang("restriction"); %> <% getLang("config"); %></a></li>
			<li><a href="wlactrl_5g.asp" target="view" onfocus="blur();">MAC <% getLang("address"); %> <% getLang("filtering"); %></a></li>

			<li class="admin"><a href="wl1_wmm.asp" target="view" onfocus="blur();">WMM <% getLang("config"); %></a></li>


			<li><a href="wl1_handover.asp" target="view" onfocus="blur();">HANDOVER <% getLang("config"); %></a></li>
			<!-- <li class="admin"><a href="lg_oui.asp" target="view" onfocus="blur();">LG OUI <% getLang("ok"); %></a></li> -->

			<li><a href="wl1_stainfo.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("link_status"); %></a></li>

			<li><a href="wl1_statistics.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("statistics"); %></a></li>

			<li><a href="wlsurvey_5g.asp" target="view" onfocus="blur();"><% getLang("site_survey"); %></a></li>

			<li><a href="wlwps5g.asp" target="view" onfocus="blur();">WPS <% getLang("config"); %></a></li>

		</ul>
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_2');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("wireless_lan"); %> <% getLang("management"); %> [2.4GHz]</a></li>
		<ul id="tree_sub_2" style="display:none">
			<li><a href="wlbasic2g.asp" target="view" onfocus="blur();"><% getLang("basic_setting"); %></a></li>
			<li><a href="wlmultipleap2g.asp" target="view" onfocus="blur();">MSSID</a></li>
			<li><a href="wlbandwidth2g.asp" target="view" onfocus="blur();"><% getLang("bandwidth"); %> <% getLang("restriction"); %> <% getLang("config"); %></a></li>
			<li><a href="wlactrl_2g.asp" target="view" onfocus="blur();">MAC <% getLang("address"); %> <% getLang("filtering"); %></a></li>

			<li class="admin"><a href="wl0_wmm.asp" target="view" onfocus="blur();">WMM <% getLang("config"); %></a></li>

<!--

			<li class="admin"><a href="lg_oui.asp" target="view" onfocus="blur();">LG OUI <% getLang("ok"); %></a></li>

-->
			<li><a href="wl0_stainfo.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("link_status"); %></a></li>

			<li><a href="wl0_statistics.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("statistics"); %></a></li>

			<li><a href="wlsurvey_2g.asp" target="view" onfocus="blur();"><% getLang("site_survey"); %></a></li>

			<li><a href="wlwps2g.asp" target="view" onfocus="blur();">WPS <% getLang("config"); %></a></li>

		</ul>
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_3');"><img id="treeimg" src="/img/basic/nolines_plus.gif">NAT/<% getLang("router"); %> <% getLang("management"); %></a></li>
		<ul id="tree_sub_3" style="display:none">

			<li><a href="static_mapping.asp" target="view" onfocus="blur();"><% getLang("internal"); %><% getLang("server"); %></a></li>

			<li><a href="portfw.asp" target="view" onfocus="blur();"><% getLang("portfw"); %></a></li>
			<li><a href="dmz.asp" target="view" onfocus="blur();">DMZ <% getLang("config"); %></a></li>
		</ul>
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_4');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("security"); %> <% getLang("function"); %></a></li>
		<ul id="tree_sub_4" style="display:none">

			<li><a href="netacl.asp" target="view" onfocus="blur();">IPv4/6 <% getLang("filtering"); %></a></li>


			<li><a href="port_mac_filter.asp" target="view" onfocus="blur();">MAC <% getLang("filtering"); %></a></li>

			<li><a href="dos.asp" target="view" onfocus="blur();">DoS <% getLang("defense_setting"); %></a></li>
		</ul>

		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_5');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("traffic"); %> <% getLang("management"); %></a></li>
		<ul id="tree_sub_5" style="display:none">
			<li class="admin"><a href="qos.asp" target="view" onfocus="blur();">QoS <%getLang("config"); %></a></li>
			<li class="admin"><a href="qosclassify.asp" target="view" onfocus="blur();">IPv4 QoS Policy <%getLang("config"); %></a></li>
			<li class="admin"><a href="qosremark.asp" target="view" onfocus="blur();">QoS Remark <%getLang("config"); %></a></li>
			<li><a href="port_ratelimit.asp" target="view" onfocus="blur();"><%getLang("traffic"); %><%getLang("restriction"); %> <%getLang("config"); %></a></li>
		</ul>

		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_6');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("special"); %> <% getLang("function"); %></a></li>
		<ul id="tree_sub_6" style="display:none">


			<li class="admin"><a href="port_restrict.asp" target="view" onfocus="blur();">MAC <% getLang("address"); %> <% getLang("restriction"); %> <% getLang("config"); %></a></li>



			<li class="admin"><a href="stormctrl.asp" target="view" onfocus="blur();">Storm <% getLang("control"); %> <% getLang("config"); %></a></li>


			<li><a href="port_mirror.asp" target="view" onfocus="blur();"><% getLang("port"); %> <% getLang("mirroring"); %> <% getLang("config"); %></a></li>


			<li class="admin_wan"><a href="igmp.asp" target="view" onfocus="blur();">IGMP <% getLang("config"); %></a></li>


			<li><a href="vow.asp" target="view" onfocus="blur();">VoW <% getLang("config"); %></a></li>


			<li class="admin"><a href="vlan.asp" target="view" onfocus="blur();">VLAN <% getLang("config"); %></a></li>


			<li class="admin_wan"><a href="netstat_ss.asp" target="view" onfocus="blur();">NETSTAT <% getLang("info"); %></a></li>


			<li><a href="wireless_restrict.asp" target="view" onfocus="blur();"><% getLang("internet"); %> <% getLang("access2"); %> <% getLang("restriction"); %> <% getLang("service"); %></a></li>


			<li class="admin"><a href="easymesh.asp" target="view" onfocus="blur();">EasyMesh</a></li>


			<li class="admin"><a href="wlredirection.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("web_redir"); %></a></li>

		</ul>
		<li><a style="background-color:#4098e1;padding-left:16px;border-bottom:1px solid #90bade;" target="view" onfocus="blur();" onclick="TreeMenu(this,'tree_sub_7');"><img id="treeimg" src="/img/basic/nolines_plus.gif"><% getLang("system"); %> <% getLang("management"); %></a></li>
		<ul id="tree_sub_7" style="display:none">

			<li><a href="port_statistics.asp" target="view" onfocus="blur();"><% getLang("port"); %> <% getLang("statistics"); %> <% getLang("info"); %></a></li>


			<li><a href="statistics.asp" target="view" onfocus="blur();"><% getLang("connection"); %> <% getLang("statistics"); %> <% getLang("info"); %></a></li>


			<li><a href="ethstainfo.asp" target="view" onfocus="blur();"><% getLang("wired"); %> <% getLang("station"); %> <% getLang("info"); %></a></li>

			<li><a href="wlstainfo.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("station"); %> <% getLang("info"); %></a></li>

			<li><a href="syslog.asp" target="view" onfocus="blur();"><% getLang("syslog"); %></a></li>

			<li><a href="upload.asp" target="view" onfocus="blur();"><% getLang("firmware_up"); %></a></li>
			<li><a id="password" href="password.asp" target="view" onfocus="blur();"><% getLang("password"); %> <% getLang("change"); %></a></li>

			<li><a href="system_management.asp" target="view" onfocus="blur();"><% getLang("system"); %> <% getLang("management"); %></a></li>


			<li class="admin"><a href="snmp.asp" target="view" onfocus="blur();">SNMP <% getLang("config"); %></a></li>


			<li class="admin"><a href="autoupgrade.asp" target="view" onfocus="blur();"><% getLang("remote"); %><% getLang("server"); %><% getLang("management"); %> <% getLang("config"); %></a></li>


			<li class="admin"><a href="uhp.asp" target="view" onfocus="blur();">Hole Punching <% getLang("config"); %></a></li>


			<li><a href="autoreset.asp" target="view" onfocus="blur();"><% getLang("autoboot"); %> <% getLang("config"); %></a></li>


			<li><a href="smartreset.asp" target="view" onfocus="blur();"><% getLang("wireless"); %> <% getLang("smart_reset"); %> <% getLang("config"); %></a></li>


			<li><a href="utilization.asp" target="view" onfocus="blur();">CPU <% getLang("statistics"); %></a></li>

			<li><a href="self_check.asp" target="view" onfocus="blur();"><% getLang("self"); %><% getLang("diagnosis"); %> <% getLang("function"); %></a></li>

			<li class="admin"><a href="telnetd.asp" target="view" onfocus="blur();"><% getLang("telnet"); %> <% getLang("config"); %></a></li>



			<li class="admin"><a href="sshd.asp" target="view" onfocus="blur();">SSH <% getLang("config"); %></a></li>



			<li><a href="led_off.asp" target="view" onfocus="blur();"><% getLang("led_off"); %></a></li>

			<li><a href="select_language.asp" target="view" onfocus="blur();">Language <% getLang("setup"); %></a></li>

			<li><a href="logout.asp" target="view" onfocus="blur();"><% getLang("logout"); %></a></li>
		</ul>
	</div>
</body>
</html>
