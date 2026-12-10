<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String uri = request.getRequestURI();
	

	int header_mem_num = CommunityUtilDao.memberNum(session);

	boolean headerAdmin =
    CommunityDao.getInstance().isAdmin(header_mem_num);
    // [추가] 장바구니 개수
    estimate.CartBean headerCart = (estimate.CartBean)session.getAttribute("cart");
    int headerCartCount = 0;
    if(headerCart != null){
        headerCartCount = headerCart.getAllProducts().size();
    }

    // [추가] 마이페이지 화면인지
    boolean isMypage = uri.contains("cartList") || uri.contains("estimateList") || uri.contains("estimateDetail")
                    || uri.contains("orderForm") || uri.contains("orderList") || uri.contains("orderDetail");
%>
<style>
.header_table {
    position: sticky;
    top: 0;
    z-index: 1000;
}

.header a {
    font-family: 'Pretendard', 'Noto Sans KR', '맑은 고딕', 'Malgun Gothic', sans-serif;
    font-size: 15px;
    font-weight: 700;
    letter-spacing: -0.3px;
    color: #e5e7eb;
    text-decoration: none;
    margin: 0 12px;
    padding-bottom: 6px;
    border-bottom: 2px solid transparent;
}

/* 현재 페이지 메뉴 밑줄 및 강조 색상 */
.header a.active {
    color: #3b82f6;
    border-bottom: 2px solid #3b82f6;
}

.btn-login {
    display: inline-block;          /* a 태그에 여백(padding)이 정상 적용되게 함 */
    padding: 6px 22px;              /* 위아래 6px, 좌우 22px 여백으로 가로가 긴 비율 맞춤 */
    background-color: transparent;  /* 배경 투명 (헤더의 어두운 배경색이 그대로 비침) */
    color: #ffffff;                 /* 흰색 글씨 */
    border: 1px solid #6c757d;      /* 얇은 회색 테두리 */
    border-radius: 6px;             /* 모서리 둥글게 */
    font-size: 13px;
    font-weight: 700;
    text-decoration: none;          /* 밑줄 제거 */
    transition: 0.2s;               /* 마우스 올릴 때 부드럽게 변함 */
}

/* 마우스를 올렸을 때(hover) 효과 */
.btn-login:hover {
    background-color: #343a40;
    border-color: #adb5bd;
}

/* [추가] 로그인한 회원 별명 */
.header-user {
    margin-right: 12px;
    color: #e5e7eb;
    font-size: 13px;
    font-weight: 700;
    vertical-align: middle;
}

/* [추가] 마이페이지(가방) 아이콘 */
.btn-bag {
    position: relative;
    display: inline-block;
    vertical-align: middle;
    margin-right: 16px;
    color: #ffffff;
    line-height: 0;
}
.btn-bag:hover, .btn-bag.active { color: #3b82f6; }
.bag-count {
    position: absolute;
    top: -6px;
    right: -9px;
    min-width: 17px;
    padding: 0 4px;
    border-radius: 9px;
    background-color: #3b82f6;
    color: #ffffff;
    font-size: 11px;
    font-weight: 700;
    line-height: 17px;
    text-align: center;
}

* {
    box-sizing: border-box; /* padding을 줘도 가로 스크롤바가 생기지 않게 함 */
}
html, body {
    margin: 0;
    padding: 0;
    width: 100%;
}

/* 관리자 버튼 */

.admin-name {
    color: #3b82f6;
    font-size: 14px;
    font-weight: 700;
    margin-right: 4px;
    text-decoration: none;
    cursor: pointer;
}

.admin-name:hover {
    color: #60a5fa;
    text-decoration: underline;
}
</style>

<table width="100%" cellspacing="0" class="header_table">
	<tr height="50" bgcolor="black">
		<td width="20%" style="padding-left: 20px;">
			<%-- [추가] 로고 누르면 메인 화면으로 --%>
			<a href="<%=request.getContextPath()%>/main.jsp">
				<img src="<%=request.getContextPath()%>/images/techon_white.png" width="90" height="30" border="0">
			</a>
		</td>

		<td width="60%" align="center" class="header">
			<%-- [수정] 마이페이지(/estimate/)에서는 견적 밑줄 안 생기게 --%>
			<a href="<%=request.getContextPath()%>/product/product_main.jsp"
			   class="<%= uri.contains("/product/") ? "active" : "" %>">견적</a>
			<a href="<%=request.getContextPath()%>/repair/repair_main.jsp"
			   class="<%= uri.contains("/repair/") ? "active" : "" %>">수리</a>
			<a href="<%=request.getContextPath()%>/rental/rental_main.jsp"
			   class="<%= uri.contains("/rental/") ? "active" : "" %>">대여</a>
			<a href="<%=request.getContextPath()%>/community/community_main.jsp"
			   class="<%= uri.contains("/community/") ? "active" : "" %>">커뮤니티</a>
		</td>

		<td width="20%" align="right" style="padding-right: 20px;">
			<%-- [추가] 마이페이지(가방) 아이콘 --%>
			<a href="<%=request.getContextPath()%>/estimate/cartList.jsp"
			   class="btn-bag <%= isMypage ? "active" : "" %>" title="마이페이지">
				<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor"
				     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
					<path d="M5 8h14l-1 12H6L5 8z"/>
					<path d="M9 8V6a3 3 0 0 1 6 0v2"/>
				</svg>
				<% if(headerCartCount > 0){ %><span class="bag-count"><%=headerCartCount %></span><% } %>
			</a>
			<%-- [추가] 로그인 상태면 별명 + 로그아웃 --%>
			<% if(session.getAttribute("mem_num") == null){ %>
				<a href="<%=request.getContextPath()%>/member/login.jsp" class="btn-login">로그인</a>
			<% }else{ %>
			
			<% if(headerAdmin){ %>

                        <a href="<%=request.getContextPath()%>/admin/admin_main.jsp"
                            class="admin-name">[관리자]</a>

                    <% } %>
			
				<span class="header-user"><%=session.getAttribute("mem_nickname") %>님</span>
				<a href="<%=request.getContextPath()%>/member/logout.jsp" class="btn-login">로그아웃</a>
			<% } %>
		</td>
	</tr>
	</table>

