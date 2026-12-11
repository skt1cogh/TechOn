<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%
    	request.setCharacterEncoding("UTF-8");
    %>
	<jsp:useBean id="bean" class="member.MemberBean"/>
	<jsp:setProperty property="*" name="bean"/>
	
	<%
	String address = request.getParameter("address");
	String addressdeep = request.getParameter("addressDeep");
	address = address + " " + addressdeep;
	%>
	<jsp:setProperty property="address" name="bean" value="<%=address %>"/>
	<%
	MemberDao mdao = MemberDao.getInstance();
	int cnt = mdao.memberInsert(bean); 
	String msg, url;
	if(cnt > 0){
		msg = "회원가입 성공 하셨습니다.";
		url = "login.jsp";
	}else{
		msg = "회원가입 실패 하셨습니다.";
		url = "register.jsp";
	}
	%>
	
	<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
	</script>