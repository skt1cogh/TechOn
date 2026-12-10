<%@page import="estimate.CartItem"%><%@page import="product.ProductBean"%><%@page import="product.ProductDao"%><%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%><%-- 장바구니 담기 (페이지 이동 없이) : 성공하면 OK, 아니면 알림 문구 --%>
    <jsp:useBean id="cart" class="estimate.CartBean" scope="session"/><%
	int prod_num = Integer.parseInt(request.getParameter("prod_num"));

	String qty = request.getParameter("qty");
	if(qty == null || qty.equals("")){
		qty = "1";
	}

	String msg = "OK";

	ProductDao pdao = ProductDao.getInstance();
	ProductBean pb = pdao.selectByNum(prod_num);

	int already = 0;
	for(CartItem item : cart.getAllProducts()){
		if(item.getProd_num() == prod_num){
			already = item.getQty();
		}
	}

	if(Integer.parseInt(qty) < 1){
		msg = "수량은 1개 이상이어야 합니다.";
	}else if(pb == null){
		msg = "없는 상품입니다.";
	}else if(pb.getProd_stat() != null && !pb.getProd_stat().equals("판매중")){
		msg = "지금은 구매할 수 없는 상품입니다. (상태: " + pb.getProd_stat() + ")";
	}else if(pb.getStock() < already + Integer.parseInt(qty)){
		msg = "재고가 부족합니다. (남은 재고: " + pb.getStock() + "개, 이미 담은 수량: " + already + "개)";
	}else{
		cart.addProduct(prod_num + "", qty);
	}

	out.print(msg);
%>
