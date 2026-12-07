<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String sort = request.getParameter("sort");

	String order= "";
	if(sort.equals("new")){
		order = "prod_num desc";
	} else if(sort.equals("expensive")){
		order = "price desc";
	} else if(sort.equals("cheap")){
		order = "price asc";
	}
	
	ProductDao pdao = ProductDao.getInstance();
	pdao.sortProduct(order);  
%>