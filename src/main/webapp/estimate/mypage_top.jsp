<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 마이페이지 공통 위쪽 (왼쪽 메뉴) --%>

<%@include file="estimate_top.jsp"%>
<style>

	.mypage { display: flex; gap: 28px; align-items: flex-start; }
	.mypage-content { flex: 1; min-width: 0; }

	.mypage-menu { width: 210px; padding: 0; overflow: hidden; }
	.mypage-menu h3 { padding: 22px 24px; font-size: 20px; border-bottom: 1px solid var(--border-light); }
	.mypage-menu a { display: block; padding: 14px 24px; font-weight: 600; color: #495057; border-left: 3px solid transparent; }
	.mypage-menu a:hover { background-color: #f8f9fa; color: var(--primary-blue); }
	.mypage-menu a.on { color: var(--primary-blue); background-color: #eef5fd; border-left: 3px solid var(--primary-blue); }
	.menu-count { float: right; min-width: 22px; padding: 0 6px; border-radius: 11px; text-align: center;
		font-size: 12px; line-height: 22px; background-color: var(--primary-blue); color: white; }

	.paging { text-align: center; margin-top: 20px; }
	.paging a { display: inline-block; min-width: 32px; padding: 6px 8px; margin: 0 2px;
		border: 1px solid var(--border-light); border-radius: 6px; color: #495057; }
	.paging a:hover { border-color: var(--primary-blue); color: var(--primary-blue); }
	.paging a.on { background-color: var(--primary-blue); border-color: var(--primary-blue); color: white; }
</style>
<%
	estimate.CartBean menuCart = (estimate.CartBean)session.getAttribute("cart");
	int menuCartCount = 0;
	if(menuCart != null){
		menuCartCount = menuCart.getAllProducts().size();
	}
	String nowUri = request.getRequestURI();
%>
	<div class="mypage">

		<!-- 마이페이지 메뉴 -->
		<div class="card mypage-menu">
			<h3>마이페이지</h3>
			<a href="<%=request.getContextPath() %>/estimate/cartList.jsp"
			   class="<%= nowUri.contains("cartList") || nowUri.contains("orderForm") ? "on" : "" %>">
				장바구니
				<% if(menuCartCount > 0){ %><span class="menu-count"><%=menuCartCount %></span><% } %>
			</a>
			<a href="<%=request.getContextPath() %>/estimate/estimateList.jsp"
			   class="<%= nowUri.contains("estimateList") || nowUri.contains("estimateDetail") ? "on" : "" %>">내 견적서</a>
			<a href="<%=request.getContextPath() %>/estimate/orderList.jsp"
			   class="<%= nowUri.contains("orderList") || nowUri.contains("orderDetail") ? "on" : "" %>">주문 내역</a>

		</div>

		<div class="mypage-content">
