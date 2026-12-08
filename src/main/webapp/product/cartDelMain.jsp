<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 상품 메인 장바구니 칸에서 상품 삭제 --%>
cartAside.jsp(prod_num) => cartDelMain.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");

	cart.removeProduct(prod_num);

	response.sendRedirect("product_main.jsp");
%>
