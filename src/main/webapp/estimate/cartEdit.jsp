<%@page import="estimate.CartItem"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
cartList.jsp, estimateMain.jsp(prod_num, qty) => cartEdit.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	String prod_num = request.getParameter("prod_num");
	String qty = request.getParameter("qty");
	String t = request.getParameter("t"); // 견적 짜기 화면에서 왔을 때만 넘어옴 (대분류 번호)
	String m = request.getParameter("m"); // (중분류 번호)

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

	if(t != null){
		// 견적 짜기 화면에서 +, - 를 눌렀으면 그 화면으로 바로 돌아가기
		response.sendRedirect("estimateMain.jsp?t=" + t + "&m=" + m);
		return;
	}
%>
<script type="text/javascript">
	alert('수량이 변경되었습니다.');
	location.href = "cartList.jsp";
</script>
