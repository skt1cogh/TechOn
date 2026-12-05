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
	int cnt = mdao.memberPwFind(bean); 
	String msg, url;
	if(cnt > 0){
		msg = "당신의 비밀번호는 " + "입니다";
		url = "login.jsp";
	}else{
		msg = "비밀번호 찾기 실패 하셨습니다.";
		url = "findIdPw.jsp";
	}
	%>
	
	<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
	</script>
    