<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
상품상세(prod_num, qty) => cartAdd.jsp<br>
<!-- 몇번상품, 몇개 담기 -->

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");

	if(qty == null){ // 수량이 안 넘어오면 1개
		qty = "1";
	}

	System.out.println("상품번호:" + prod_num);
	System.out.println("담은수량:" + qty);

	cart.addProduct(prod_num, qty);

	response.sendRedirect("cartList.jsp");
%>
