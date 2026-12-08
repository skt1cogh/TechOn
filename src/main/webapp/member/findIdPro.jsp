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
	String name = request.getParameter("name");
	String email = request.getParameter("email");
	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.memberIdFind(bean); 
	String msg, url;
	if(mb.getName().equals(name) && mb.getEmail().equals(email)){
		msg = "당신의 아이디는 " +mb.getId()+ "입니다";
		url = "login.jsp"; 
	}else{
		msg = "해당 정보에 부합하는 회원이 없습니다.";
		url = "findIdPw.jsp";
	}
	%>
	
	<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
	</script>