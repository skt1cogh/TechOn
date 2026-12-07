<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
estimateList.jsp, estimateDetail.jsp(est_num) => estimateDelPro.jsp<br>

<%
	// TODO: 파트 1 로그인이 완성되면 세션(loginMember)에서 꺼내도록 바꾸기
	int mem_num = 1; // 테스트용 회원

	int est_num = Integer.parseInt(request.getParameter("est_num"));

	EstimateDao edao = EstimateDao.getInstance();
	int cnt = edao.deleteEstimate(est_num, mem_num);

	String msg;
	if(cnt > 0){
		msg = "견적서를 삭제했습니다.";
	}else{
		msg = "견적서 삭제에 실패했습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href = "estimateList.jsp";
</script>
