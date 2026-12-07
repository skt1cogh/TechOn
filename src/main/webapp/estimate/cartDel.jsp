<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
cartList.jsp(prod_num) => cartDel.jsp<br>
<!-- prod_num=all 이면 전체 비우기 -->

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");

	if(prod_num.equals("all")){
		cart.removeAllProduct();
	}else{
		cart.removeProduct(prod_num);
	}

	response.sendRedirect("cartList.jsp");
%>
