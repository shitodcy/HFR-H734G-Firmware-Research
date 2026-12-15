<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN"
	"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml" lang="kr" xml:lang="kr">
<head>
	<meta http-equiv="Content-Type" content="text/html; charset=euc-kr" />
	<meta http-equiv="Content-Script-Type" content="text/javascript" />
	<meta http-equiv="Content-Style-Type" content="text/css" />

	<meta http-equiv="Pragma" content="no-cache" />
	<meta http-equiv="Cache-control" content="no-cache" />

	<title></title>

	<!-- favicon
	<link rel="icon" type="image/png" href="/img/favicon.png" />
	<link rel="shortcut icon" href="/img/favicon.ico" />
	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

	<!-- css
	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->
	<link rel="stylesheet" type="text/css" href="/css/main.css" /> 
	<!--[if lte IE 8]>
	<link rel="stylesheet" type="text/css" href="/css/main.ie.css" />
	<![endif]-->
	<!--[if lte IE 6]>
	<link rel="stylesheet" type="text/css" href="/css/main.ie6.css" />
	<![endif]-->
	<!--[if IE 7]>
	<link rel="stylesheet" type="text/css" href="/css/main.ie7.css" />
	<![endif]-->
	<!--[if IE 8]>
	<link rel="stylesheet" type="text/css" href="/css/main.ie8.css" />
	<![endif]-->

	<!-- js
	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->
	<script type="text/javascript" src="/js/jquery-1.9.0.min.js"></script>

	<!-- common -->
	<script type="text/javascript" src="/js/util_gw.js"></script>

	<!-- validate -->
	<script type="text/javascript" src="/js/jquery.validate.js"></script>
	<script type="text/javascript" src="/js/additional-methods.js"></script>

	<!-- png fix
	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->
	<!--[if lte IE 6]>
	<script type="text/javascript"
		src="/js/DD_belatedPNG_0.0.8a-min.js"></script>
	<script type="text/javascript">//<![CDATA[
	$(function() {
		$('.png').each(function() {
			DD_belatedPNG.fixPng(this);
		});
	});
	//]]></script>
	<![endif]-->
</head>

<script type="text/javascript">//<![CDATA[
var urlArray = window.top.location.href.split('/');
if(urlArray[3] != "home.asp"){
	location.href = urlArray[0]+'//'+urlArray[2]+"/home.asp";
}

function Load_Setup() {
	var Form = document.formSelect_Language;

	try {
		if (parent._langUpdated) {
			parent._langUpdated = false;
			if (parent.frames.code) parent.frames.code.location.reload();
			if (parent.frames.top_menu) parent.frames.top_menu.location.reload();
		}
	} catch (e) {}

	var lang_mode = '<% write(getIndex("web_language")); %>';
	if (lang_mode == '0')
		Form.select_lang[0].checked = true;
	else if (lang_mode == '1')
		Form.select_lang[1].checked = true;
	else 
		Form.select_lang[0].checked = true;
}

function logout_check() { 
	start_logout = setTimeout('autologout()', <% get_auto_logout(); %>);
}

</script>

<script type="text/javascript">

		$(document).ready(function() {
			$("#formSelect_Language").validate({
				submitHandler : function(form) {
 /* CONFIG_CONFIRM_REBOOT_MSG_TY */
//			alert("<% getLang("msg_inform_save"); %>");
 /* CONFIG_CONFIRM_REBOOT_MSG_TY */
					document.formSelect_Language.submit();					 
				   }
			});
			$('input[name="save"]').click(function() {
				$('input[name="cmd"]').val("set");
				try { parent._langUpdated = true; } catch (e) {}
			});


			$('.with-content').click(function() {
				clearTimeout(start_logout);
				logout_check();
			});

		});

</script>
<blockquote>

<body class="with-content" onLoad="Load_Setup(); logout_check();">


<div id="content" class="dform">

<form action=/goform/formSelect_Language method=POST name="formSelect_Language" id="formSelect_Language">

<table class="simple">
	<thead>
	<tr>
		<th colspan="2" >
			Language <% getLang("setup"); %>
		</th>
	</tr>
	</thead>
	<tr>
		<th>
			Language <% getLang("setup"); %>
		</th>
			<td>
			<label for="sel_kor">
				<input type="radio" 
					id="sel_kor" name="select_lang" value="kor"/>Korean
			</label>
			<label for="sel_eng">
				<input type="radio" 
					id="sel_eng" name="select_lang" value="eng"/>English
			</label>
			</td>
		</tr>
	<tr>
		<td colspan="2" align="right">
			<input type="hidden" value="/select_language.asp" name="submit-url">
			<input type="button" value="<% getLang("cancel"); %>" name="refresh" 
			onClick="javascript: window.location.reload()" style="width:100px">
			<input type="submit" value="<% getLang("save"); %>" name="save" style="width:100px">

			<input type="hidden" value="" name="cmd">
		</td>
	</tr>
</table>

</form>
</div>
</body>
</blockquote>
</html>
