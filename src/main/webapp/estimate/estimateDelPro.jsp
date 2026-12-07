<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 견적서 삭제 --%>
estimateList.jsp, estimateDetail.jsp(est_num) => estimateDelPro.jsp<br>

<%
	// 로그인 확인
	if(session.getAttribute("mem_num") == null){
%>
		<script type="text/javascript">
			alert('로그인이 필요합니다.');
			location.href = "<%=request.getContextPath()%>/member/login.jsp";
		</script>
<%
		return;
	}
	int mem_num = (Integer)session.getAttribute("mem_num");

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
