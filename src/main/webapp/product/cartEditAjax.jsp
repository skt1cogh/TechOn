<%@page import="estimate.CartItem"%><%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%><%-- 장바구니 칸 수량 늘리기 / 줄이기 (페이지 이동 없이) : 성공하면 OK --%>
    <jsp:useBean id="cart" class="estimate.CartBean" scope="session"/><%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");

	String msg = "OK";

	// 수량이 0이 되면 장바구니에서 삭제
	if(Integer.parseInt(qty) < 1){
		cart.removeProduct(prod_num);
	}else{
		for(CartItem item : cart.getAllProducts()){
			if(item.getProd_num() == Integer.parseInt(prod_num) && item.getStock() < Integer.parseInt(qty)){
				msg = "재고가 부족합니다. (남은 재고: " + item.getStock() + "개)";
			}
		}

		if(msg.equals("OK")){
			cart.setEdit(prod_num, qty);
		}
	}

	out.print(msg);
%>
