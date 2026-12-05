<%@page import="estimate.CartItem"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
cartList.jsp(prod_num, qty) => cartEdit.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");

	// 수량은 1개 이상
	if(Integer.parseInt(qty) < 1){
%>
		<script type="text/javascript">
			alert('수량은 1개 이상이어야 합니다.');
			history.back();
		</script>
<%
		return;
	}

	// 재고보다 많이 담을 수 없음
	for(CartItem item : cart.getAllProducts()){
		if(item.getProd_num() == Integer.parseInt(prod_num) && item.getStock() < Integer.parseInt(qty)){
%>
			<script type="text/javascript">
				alert('재고가 부족합니다. (남은 재고: <%=item.getStock()%>개)');
				history.back();
			</script>
<%
			return;
		}
	}

	cart.setEdit(prod_num, qty);
%>
<script type="text/javascript">
	alert('수량이 변경되었습니다.');
	location.href = "cartList.jsp";
</script>
