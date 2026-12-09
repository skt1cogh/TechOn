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
<style>
	.em-cart-list .ca-left{display:flex;flex-direction:column;gap:6px}
	.em-cart-list .ca-right{display:flex;flex-direction:column;align-items:flex-end;gap:6px}
	.em-cart-list .ca-qty{display:flex;align-items:center;gap:8px}
	.em-cart-list .ca-qty a{
		width:24px;height:24px;line-height:22px;text-align:center;
		border:1px solid #e5e7eb;border-radius:6px;font-weight:700;color:#111827;
	}
	.em-cart-list .ca-qty a:hover{border-color:#3b82f6;color:#3b82f6}
	.em-cart-list .ca-qty b{min-width:16px;text-align:center}
	.em-cart-list .ca-del{font-size:12px;color:#9ca3af}
	.em-cart-list .ca-del:hover{color:#ef4444}
</style>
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
			<div class="ca-left">
				<span><%=item.getProd_name() %></span>
				<div class="ca-qty">
					<a href="<%=asideCtx %>/product/cartEditMain.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() - 1 %>">-</a>
					<b><%=item.getQty() %></b>
					<a href="<%=asideCtx %>/product/cartEditMain.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() + 1 %>">+</a>
				</div>
			</div>
			<div class="ca-right">
				<span class="p"><%=asideDf.format(item.getTotalPrice()) %>원</span>
				<a href="<%=asideCtx %>/product/cartDelMain.jsp?prod_num=<%=item.getProd_num() %>" class="ca-del">삭제</a>
			</div>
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
