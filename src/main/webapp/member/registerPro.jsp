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
	int cnt = mdao.memberInsert(bean); 
	
	%>