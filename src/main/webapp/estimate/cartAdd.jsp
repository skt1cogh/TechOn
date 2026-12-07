<%@page import="product.ProductDao"%>
<%@page import="product.ProductBean"%>
<%@page import="estimate.CartItem"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 장바구니 담기 (재고 확인 후 담기) --%>
상품상세(prod_num, qty) => cartAdd.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");

	if(qty == null){
		qty = "1";
	}

	System.out.println("상품번호:" + prod_num);
	System.out.println("담은수량:" + qty);

	ProductDao pdao = ProductDao.getInstance();
	ProductBean pb = pdao.selectByNum(Integer.parseInt(prod_num));

	int already = 0;
	for(CartItem item : cart.getAllProducts()){
		if(item.getProd_num() == Integer.parseInt(prod_num)){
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

	if(pb.getStock() < already + Integer.parseInt(qty)){
%>
		<script type="text/javascript">
			alert('재고가 부족합니다. (남은 재고: <%=pb.getStock()%>개, 이미 담은 수량: <%=already%>개)');
			history.back();
		</script>
<%
		return;
	}

	cart.addProduct(prod_num, qty);

	response.sendRedirect("cartList.jsp");
%>
