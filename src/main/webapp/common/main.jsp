<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>TechOn</title>
<link rel="stylesheet" href="<%=request.getContentLength()%>/style.css">
</head>
<body>
<%
    String loginId = (String) session.getAttribute("loginId");
%>
<header class="header-dark">
    <a href="${pageContext.request.contextPath}/main.jsp" class="logo-wrap">
        <span class="logo-icon">
            <span class="logo-icon-t">T</span>
        </span>
        <span>
            <span class="logo-text-tech">Tech</span><span class="logo-text-on">On</span>
        </span>
    </a>

    <nav class="nav-menu">
        <a href="<%=request.getContentLength()%>/estimate/main.jsp">견적</a>
        <a href="<%=request.getContentLength()%>/repair/main.jsp">수리</a>
        <a href="<%=request.getContentLength()%>/rental/main.jsp">대여</a>
        <a href="<%=request.getContentLength()%>/community/main.jsp">커뮤니티</a>
    </nav>

    <div>
<%
    if (loginId == null) {
%>
        <a href="${pageContext.request.contextPath}/member/login.jsp" class="btn-login">로그인</a>
<%
    } else {
%>
        <a href="${pageContext.request.contextPath}/member/logout.jsp" class="btn-login">로그아웃</a>
<%
    }
%>
    </div>
</header>

<main class="container">
    <div class="card">
        <h1>TechOn 메인</h1>
        <p>견적, 수리, 대여 서비스를 한곳에서 이용하세요.</p>
        <a href="${pageContext.request.contextPath}/estimate/list.jsp" class="btn-primary">견적 바로가기</a>
    </div>
</main>
</body>
</html>