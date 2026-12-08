<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%--
	마이페이지 공통 위쪽
	헤더(estimate_top.jsp) + 왼쪽 마이페이지 메뉴를 한 번에 불러옴
	장바구니, 내 견적서 목록, 견적서 상세에서 사용
--%>
<%@include file="estimate_top.jsp"%>
<style>
	/* 왼쪽 메뉴 + 오른쪽 내용 */
	.mypage { display: flex; gap: 28px; align-items: flex-start; }
	.mypage-content { flex: 1; min-width: 0; }

	.mypage-menu { width: 210px; padding: 0; overflow: hidden; }
	.mypage-menu h3 { padding: 22px 24px; font-size: 20px; border-bottom: 1px solid var(--border-light); }
	.mypage-menu a { display: block; padding: 14px 24px; font-weight: 600; color: #495057; border-left: 3px solid transparent; }
	.mypage-menu a:hover { background-color: #f8f9fa; color: var(--primary-blue); }
	.mypage-menu a.on { color: var(--primary-blue); background-color: #eef5fd; border-left: 3px solid var(--primary-blue); }
	.menu-count { float: right; min-width: 22px; padding: 0 6px; border-radius: 11px; text-align: center;
		font-size: 12px; line-height: 22px; background-color: var(--primary-blue); color: white; }
</style>
<%
	// 왼쪽 메뉴에 장바구니 개수 표시 (세션에 담긴 장바구니 꺼내기)
	estimate.CartBean menuCart = (estimate.CartBean)session.getAttribute("cart");
	int menuCartCount = 0;
	if(menuCart != null){
		menuCartCount = menuCart.getAllProducts().size();
	}
	String nowUri = request.getRequestURI();
%>
	<div class="mypage">

		<!-- 왼쪽 마이페이지 메뉴 -->
		<div class="card mypage-menu">
			<h3>마이페이지</h3>
			<a href="<%=request.getContextPath() %>/estimate/cartList.jsp"
			   class="<%= nowUri.contains("cartList") ? "on" : "" %>">
				장바구니
				<% if(menuCartCount > 0){ %><span class="menu-count"><%=menuCartCount %></span><% } %>
			</a>
			<a href="<%=request.getContextPath() %>/estimate/estimateList.jsp"
			   class="<%= nowUri.contains("estimateList") || nowUri.contains("estimateDetail") ? "on" : "" %>">내 견적서</a>
			<%-- 파트 1의 회원정보 수정 등이 생기면 여기에 메뉴 추가 --%>
		</div>

		<!-- 오른쪽 내용 (각 페이지 내용이 여기 들어감) -->
		<div class="mypage-content">
