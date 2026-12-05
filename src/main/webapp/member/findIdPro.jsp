<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%
    	request.setCharacterEncoding("UTF-8");
    %>
	<jsp:useBean id="bean" class="member.MemberBean"/>
	<jsp:setProperty property="*" name="bean"/>
	
	<%
	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.memberIdFind(bean); 
	String msg, url;
	if(cnt > 0){
		msg = "당신의 아이디는 " + "입니다";
		url = "login.jsp";
	}else{
		msg = "아이디 찾기 실패 하셨습니다.";
		url = "findIdPw.jsp";
	}
	%>
	
	<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
	</script>