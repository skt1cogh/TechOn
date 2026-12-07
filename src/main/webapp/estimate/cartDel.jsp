<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
cartList.jsp, estimateMain.jsp(prod_num) => cartDel.jsp<br>
<!-- prod_num=all 이면 전체 비우기 -->

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String t = request.getParameter("t"); // 견적 짜기 화면에서 왔을 때만 넘어옴
	String m = request.getParameter("m");

	if(prod_num.equals("all")){
		cart.removeAllProduct();
	}else{
		cart.removeProduct(prod_num);
	}

	if(t != null){
		response.sendRedirect("estimateMain.jsp?t=" + t + "&m=" + m);
	}else{
		response.sendRedirect("cartList.jsp");
	}
%>
