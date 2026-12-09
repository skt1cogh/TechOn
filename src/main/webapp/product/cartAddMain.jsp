<%@page import="estimate.CartItem"%>
<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 상품 메인에서 장바구니 담기 --%>
product_main.jsp(prod_num) => cartAddMain.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	int prod_num = Integer.parseInt(request.getParameter("prod_num"));

	String qty = request.getParameter("qty");
	if(qty == null || qty.equals("")){
		qty = "1";
	}

	if(Integer.parseInt(qty) < 1){
%>
		<script type="text/javascript">
			alert('수량은 1개 이상이어야 합니다.');
			history.back();
		</script>
<%
		return;
	}

	ProductDao pdao = ProductDao.getInstance();
	ProductBean pb = pdao.selectByNum(prod_num);

	int already = 0;
	for(CartItem item : cart.getAllProducts()){
		if(item.getProd_num() == prod_num){
			already = item.getQty();
		}
	}

	if(pb == null){
%>
		<script type="text/javascript">
			alert('없는 상품입니다.');
			history.back();
		</script>
<%
		return;
	}

	// 판매중인 상품만 담기
	String prodStat = pb.getProd_stat();
	if(prodStat != null && !prodStat.equals("판매중")){
%>
		<script type="text/javascript">
			alert('지금은 구매할 수 없는 상품입니다. (상태: <%=prodStat%>)');
			history.back();
		</script>
<%
		return;
	}

	if(pb.getStock() < already + Integer.parseInt(qty)){
%>
		<script type="text/javascript">
			alert('재고가 부족합니다. (남은 재고: <%=pb.getStock()%>개, 이미 담은 수량: <%=already%>개)');
			history.back();
		</script>
<%
		return;
	}

	cart.addProduct(prod_num + "", qty);

	// 구매 버튼이면 바로 주문서로, 아니면 상품 메인으로
	if("yes".equals(request.getParameter("buy"))){
		response.sendRedirect(request.getContextPath() + "/estimate/orderForm.jsp");
	}else{
		response.sendRedirect("product_main.jsp");
	}
%>
