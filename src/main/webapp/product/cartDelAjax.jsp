<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%><%-- 장바구니 칸 상품 삭제 (페이지 이동 없이) : 성공하면 OK --%>
    <jsp:useBean id="cart" class="estimate.CartBean" scope="session"/><%
	String prod_num = request.getParameter("prod_num");

	cart.removeProduct(prod_num);

	out.print("OK");
%>
