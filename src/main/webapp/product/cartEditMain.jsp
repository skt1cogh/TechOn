<%@page import="estimate.CartItem"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 상품 메인 장바구니 칸에서 수량 늘리기 / 줄이기 --%>
cartAside.jsp(prod_num, qty) => cartEditMain.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");

	// 수량이 0이 되면 장바구니에서 삭제
	if(Integer.parseInt(qty) < 1){
		cart.removeProduct(prod_num);
		response.sendRedirect("product_main.jsp");
		return;
	}

	for(CartItem item : cart.getAllProducts()){
		if(item.getProd_num() == Integer.parseInt(prod_num) && item.getStock() < Integer.parseInt(qty)){
%>
			<script type="text/javascript">
				alert('재고가 부족합니다. (남은 재고: <%=item.getStock()%>개)');
				location.href = "product_main.jsp";
			</script>
<%
			return;
		}
	}

	cart.setEdit(prod_num, qty);

	response.sendRedirect("product_main.jsp");
%>
