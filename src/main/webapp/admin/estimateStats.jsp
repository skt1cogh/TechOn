<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.StatBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%--
	TODO: 파트 1 로그인이 완성되면 관리자만 들어올 수 있게 아래 코드를 이 자리에 넣기
	(Minimall main.jsp에서 admin이면 관리자 화면으로 보내던 것과 같은 생각)
        
	member.MemberBean loginMember = (member.MemberBean)session.getAttribute("loginMember");
	if(loginMember == null || !loginMember.getRole().equals("ADMIN")){
		→ alert('관리자만 볼 수 있습니다.') 띄우고 메인으로 보내고 return;
	}
--%>
<%
	EstimateDao edao = EstimateDao.getInstance();
	ArrayList<StatBean> topList = edao.getTopProducts();      // 인기 부품 TOP 10
	ArrayList<StatBean> cateList = edao.getCategoryAmount();  // 카테고리별 견적 금액
	int estCount = edao.getEstimateCount();                   // 전체 견적서 수
	int estTotal = edao.getEstimateTotal();                   // 전체 견적 금액

	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn 관리자 - 견적 통계</title>
<link rel="stylesheet" href="<%=request.getContextPath() %>/style.css">

<!-- Chart.js : 차트를 그려주는 라이브러리 (인터넷에서 불러옴) -->
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
	/* 푸터를 항상 화면 맨 아래에 붙이기 */
	body { display: flex; flex-direction: column; min-height: 100vh; }
	.container { flex: 1; width: 100%; }

	.page-title { font-size: 26px; font-weight: 800; }
	.page-desc { color: var(--text-muted); margin-bottom: 24px; }
	.num-box { width: 48%; display: inline-block; margin-bottom: 20px; margin-right: 1%; }
	.num-label { color: var(--text-muted); font-size: 14px; }
	.num-value { font-size: 28px; font-weight: 800; color: var(--primary-blue); }
	.chart-box { margin-bottom: 20px; }
	.chart-box h3 { font-size: 18px; margin-bottom: 14px; }
	.empty { color: var(--text-muted); padding: 30px; text-align: center; }
</style>
</head>
<body>

<!-- 팀 공통 헤더 -->
<%@include file="/common/header.jsp"%>

<div class="container">
	<h2 class="page-title">견적 통계</h2>
	<p class="page-desc">회원들이 저장한 견적서를 기준으로 집계합니다.</p>

	<!-- 위쪽 숫자 2개 -->
	<div class="card num-box">
		<div class="num-label">저장된 견적서</div>
		<div class="num-value"><%=df.format(estCount) %>건</div>
	</div>
	<div class="card num-box">
		<div class="num-label">전체 견적 금액</div>
		<div class="num-value"><%=df.format(estTotal) %>원</div>
	</div>

	<!-- 차트 1: 인기 부품 TOP 10 -->
	<div class="card chart-box">
		<h3>인기 부품 TOP 10 (견적서에 담긴 수량)</h3>
<%
	if(topList.size() == 0){
%>
		<div class="empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
		<canvas id="topChart" height="110"></canvas>
<%
	}
%>
	</div>

	<!-- 차트 2: 카테고리별 견적 금액 -->
	<div class="card chart-box">
		<h3>카테고리별 견적 금액</h3>
<%
	if(cateList.size() == 0){
%>
		<div class="empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
		<canvas id="cateChart" height="110"></canvas>
<%
	}
%>
	</div>
</div>

<script type="text/javascript">
<%
	if(topList.size() > 0){
%>
	// ===== 차트 1: 인기 부품 =====
	// JSP for문으로 DB 값을 자바스크립트 배열 안에 찍어 넣음
	// 결과 예) labels: ["RTX 5070", "DDR5 32GB", ...]   data: [12, 8, ...]
	new Chart(document.getElementById("topChart"), {
		type: "bar",                      // 막대 차트
		data: {
			labels: [
			<% for(StatBean sb : topList){ %>
				"<%=sb.getLabel() %>",
			<% } %>
			],
			datasets: [{
				label: "담긴 수량(개)",
				data: [
				<% for(StatBean sb : topList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#1da1f2"  // style.css의 --primary-blue 색
			}]
		},
		options: {
			indexAxis: "y"                // 가로 막대 (부품 이름이 길어서)
		}
	});
<%
	}

	if(cateList.size() > 0){
%>
	// ===== 차트 2: 카테고리별 금액 =====
	new Chart(document.getElementById("cateChart"), {
		type: "bar",
		data: {
			labels: [
			<%
				for(StatBean sb : cateList){
					String name = sb.getLabel();
					if(name.equals("OPTION")){ // 화면에는 한글로
						name = "조립옵션";
					}else{
						name = name.toUpperCase(); // cpu → CPU (SpecConfig 중분류는 소문자)
					}
			%>
				"<%=name %>",
			<% } %>
			],
			datasets: [{
				label: "견적 금액(원)",
				data: [
				<% for(StatBean sb : cateList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#00d2ff"  // style.css의 --primary-cyan 색
			}]
		}
	});
<%
	}
%>
</script>

<!-- 팀 공통 푸터 -->
<%@include file="/common/footer.jsp"%>

</body>
</html>
