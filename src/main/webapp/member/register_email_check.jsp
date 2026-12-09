<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%
    	request.setCharacterEncoding("UTF-8");
    	String check = request.getParameter("check_email");
    	
    	MemberDao mdao = MemberDao.getInstance();
    	
    	boolean flag = mdao.selectMemberEmail(check);
    	String str ;
    	if(flag){
    		str = "YES";
    		out.print(str);
    	}else{
    		str = "NO";
    		out.print(str);
    	}
    	
    %>