<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 로그아웃 (세션 전체 삭제: 로그인 정보 + 장바구니) --%>
<%
	session.invalidate();
%>
<script type="text/javascript">
	alert('로그아웃 되었습니다.');
	location.href = "<%=request.getContextPath()%>/product/product_main.jsp";
</script>
