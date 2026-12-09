<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<link href="<%=request.getContextPath() %>/admin/admin_style.css" rel="stylesheet" type="text/css">    
<%
	String mem_id = (String)session.getAttribute("mem_id");
%>

<header class="admin-header">
    <div class="header-left">
        <a href="<%=request.getContextPath()%>/admin/admin_main.jsp" class="header-logo">
            <img src="<%=request.getContextPath()%>/images/techon_dark.png" alt="TechOn">
        </a>
        <%
    String currentUri = request.getRequestURI();
%>
<nav class="top-nav">
    <a href="<%=request.getContextPath()%>/admin/admin_main.jsp"
       class="<%= (currentUri.contains("admin_main") || currentUri.contains("product")) ? "active" : "" %>">상품</a>
    <a href="<%=request.getContextPath()%>/admin/rental_repair.jsp"
       class="<%= (currentUri.contains("rental") || currentUri.contains("repair")) ? "active" : "" %>">수리/렌탈</a>
    <a href="<%=request.getContextPath()%>/admin/community.jsp"
       class="<%= currentUri.contains("community") ? "active" : "" %>">커뮤니티</a>
    <a href="<%=request.getContextPath()%>/admin/member_list.jsp"
       class="<%= currentUri.contains("member") ? "active" : "" %>">회원관리</a>
    <%-- [파트 3] 견적·주문 통계 --%>
    <a href="<%=request.getContextPath()%>/admin/estimateStats.jsp"
       class="<%= currentUri.contains("estimateStats") ? "active" : "" %>">통계</a>
</nav>
    </div>

    <div class="header-right">
        <div class="admin-profile">
            <div class="profile-avatar">AD</div>
            <div class="profile-info">
                <!-- 로그인 세션 연동 위치 -->
                <div class="profile-name"><%=mem_id %></div>
                <div class="profile-sub">TechOn 통합관리자</div>
            </div>
        </div>
        <!-- 로그아웃 경로 연결 -->
        <button type="button" class="btn-logout" onclick="location.href='<%=request.getContextPath()%>/member/logout.jsp'">로그아웃</button><%-- [파트 3] 세션 지우는 logout.jsp로 연결 --%>


        <!-- 알림 아이콘 -->
        <button type="button" class="header-icon-btn" title="알림">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 22a2 2 0 0 0 2-2h-4a2 2 0 0 0 2 2zm6-6v-5c0-3.07-1.63-5.64-4.5-6.32V4a1.5 1.5 0 0 0-3 0v.68C7.64 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2z"/>
            </svg>
            <span class="badge-count"></span><!--알림 추가해야함-->
        </button>
    </div>
</header>