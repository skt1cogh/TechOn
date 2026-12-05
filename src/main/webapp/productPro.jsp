<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<% 
	request.setCharacterEncoding("UTF-8");

	String configFd = config.getServletContext().getRealPath("images");
	//String configFd = application.getRealPath();
	
	System.out.println("configFd:"+configFd);
	
	int maxSize = 1024 * 1024 * 5;
	String encoding = "UTF-8";
	MultipartRequest multi = null;
	
	multi = new MultipartRequest(request, configFd, maxSize, encoding, new DefaultFileRenamePolicy());       
	
	
	String spec_detail = multi.getParameter("spec_detail");
	
	
	
	
%>