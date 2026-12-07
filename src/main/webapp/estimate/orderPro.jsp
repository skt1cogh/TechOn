<%@page import="product.ProductDao"%>
<%@page import="product.ProductBean"%>
<%@page import="estimate.CartItem"%>
<%@page import="estimate.OrderBean"%>
<%@page import="estimate.OrderDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 주문 처리 (주문 저장, 재고 줄이기, 장바구니 비우기) --%>
orderForm.jsp([결제하기], receiver, phone, address) => orderPro.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	request.setCharacterEncoding("UTF-8");

	String msg, url;

	// 로그인 확인
	if(session.getAttribute("mem_num") == null){
%>
		<script type="text/javascript">
			alert('로그인이 필요합니다.');
			location.href = "<%=request.getContextPath()%>/member/login.jsp";
		</script>
<%
		return;
	}
	int mem_num = (Integer)session.getAttribute("mem_num");

	ProductDao pdao = ProductDao.getInstance();
	String lackName = "";
	for(CartItem item : cart.getAllProducts()){
		ProductBean pb = pdao.selectByNum(item.getProd_num());
		if(pb == null || pb.getStock() < item.getQty()){
			lackName += item.getProd_name() + " ";
		}
	}

	if(cart.getAllProducts().size() == 0){
		msg = "장바구니가 비어 있습니다.";
		url = "cartList.jsp";

	}else if(!lackName.equals("")){
		msg = "재고가 부족한 상품이 있습니다: " + lackName;
		url = "cartList.jsp";

	}else{
		OrderBean ob = new OrderBean();
		ob.setMem_num(mem_num);
		ob.setReceiver(request.getParameter("receiver"));
		ob.setPhone(request.getParameter("phone"));
		ob.setAddress(request.getParameter("address"));

		OrderDao odao = OrderDao.getInstance();
		int cnt = odao.insertOrder(ob, cart.getAllProducts());

		if(cnt != -1){
			msg = "주문이 완료되었습니다.";
			url = "orderList.jsp";
			cart.removeAllProduct();
		}else{
			msg = "주문에 실패했습니다.";
			url = "cartList.jsp";
		}
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href = "<%=url%>";
</script>
