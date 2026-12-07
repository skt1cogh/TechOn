<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
상품상세, 견적짜기(prod_num, qty) => cartAdd.jsp<br>
<!-- 몇번상품, 몇개 담기 -->

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");
	String t = request.getParameter("t");             // 견적 짜기 화면에서 왔을 때만 넘어옴 (대분류 번호)
	String m = request.getParameter("m");             // (중분류 번호)
	String pageNum = request.getParameter("pageNum"); // 보던 페이지

	if(qty == null){ // 수량이 안 넘어오면 1개
		qty = "1";
	}

	System.out.println("상품번호:" + prod_num);
	System.out.println("담은수량:" + qty);

	cart.addProduct(prod_num, qty);

	if(t != null){
		// 견적 짜기 화면에서 담았으면 보던 카테고리, 페이지로 다시 돌아가기
		response.sendRedirect("estimateMain.jsp?t=" + t + "&m=" + m + "&pageNum=" + pageNum);
	}else{
		response.sendRedirect("cartList.jsp");
	}
%>
