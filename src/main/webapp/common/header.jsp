<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String uri = request.getRequestURI();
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

* {
    box-sizing: border-box; /* padding을 줘도 가로 스크롤바가 생기지 않게 함 */
}
html, body {
    margin: 0;
    padding: 0;
    width: 100%;
}
</style>

<table width="100%" cellspacing="0" class="header_table">
	<tr height="50" bgcolor="black">
		<td width="20%" style="padding-left: 20px;">
			<img src="<%=request.getContextPath()%>/images/techon_white.png" width="90" height="30">
		</td>
		
		<td width="60%" align="center" class="header">  
			<a href="<%=request.getContextPath()%>/estimate/estimateMain.jsp"
			   class="<%= (uri.contains("/esimate/") || uri.contains("/estimate/")) ? "active" : "" %>">견적</a>
			<a href="<%=request.getContextPath()%>/repair/repair_main.jsp"
			   class="<%= uri.contains("/repair/") ? "active" : "" %>">수리</a>
			<a href="<%=request.getContextPath()%>/rental/rental_main.jsp"
			   class="<%= uri.contains("/rental/") ? "active" : "" %>">대여</a>
			<a href="<%=request.getContextPath()%>/community/community_main.jsp"
			   class="<%= uri.contains("/community/") ? "active" : "" %>">커뮤니티</a>
		</td>
		
		<td width="20%" align="right" style="padding-right: 20px;"> 
			<a href="<%=request.getContextPath()%>/member/login.jsp" class="btn-login">로그인</a> 
		</td>
	</tr>
	</table>
	

