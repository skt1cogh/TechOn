<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.CartItem"%>
<%@page import="estimate.CartBean"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 상품 메인 오른쪽 장바구니 칸 --%>
<%
	CartBean asideCart = (CartBean)session.getAttribute("cart");

	int asideCount = 0;
	int asideTotal = 0;
	if(asideCart != null){
		asideCount = asideCart.getAllProducts().size();
		for(CartItem item : asideCart.getAllProducts()){
			asideTotal += item.getTotalPrice();
		}
	}

	DecimalFormat asideDf = new DecimalFormat("###,###");
	String asideCtx = request.getContextPath();
%>
<aside class="em-card em-cart">
	<h2 class="em-title">장바구니 <span id="cartCount"><%=asideCount %></span></h2>

<%
	if(asideCount == 0){
%>
	<div class="em-cart-empty" id="cartEmpty">담은 상품이 없어요</div>
<%
	}else{
%>
	<ul class="em-cart-list" id="cartList">
	<%
		for(CartItem item : asideCart.getAllProducts()){
	%>
		<li>
			<span><%=item.getProd_name() %> <span class="n">x <%=item.getQty() %></span></span>
			<span class="p"><%=asideDf.format(item.getTotalPrice()) %>원</span>
		</li>
	<%
		}
	%>
	</ul>
<%
	}
%>

	<div class="em-cart-total"><span>합계</span><b id="cartTotal"><%=asideDf.format(asideTotal) %>원</b></div>

	<a href="<%=asideCtx %>/estimate/cartList.jsp" class="em-cart-btn">견적서 만들기</a>
	<a href="<%=asideCtx %>/estimate/cartList.jsp" class="em-cart-btn ghost">장바구니 보기</a>
</aside>
