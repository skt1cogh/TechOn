<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.StatBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@page import="estimate.OrderDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 관리자 견적·주문 통계 --%>

<%
	// 관리자 확인
	if(session.getAttribute("mem_id") == null || !session.getAttribute("mem_id").equals("admin")){
%>
		<script type="text/javascript">
			alert('관리자만 볼 수 있습니다.');
			location.href = "<%=request.getContextPath()%>/member/login.jsp";
		</script>
<%
		return;
	}

	EstimateDao edao = EstimateDao.getInstance();
	ArrayList<StatBean> topList = edao.getTopProducts();
	ArrayList<StatBean> cateList = edao.getCategoryAmount();
	int estCount = edao.getEstimateCount();
	int estTotal = edao.getEstimateTotal();

	OrderDao odao = OrderDao.getInstance();
	ArrayList<StatBean> salesList = odao.getCategorySales();
	int orderCount = odao.getOrderCount();
	int orderTotal = odao.getOrderTotal();

	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn 관리자 - 견적·주문 통계</title>
<link rel="stylesheet" href="<%=request.getContextPath() %>/style.css">

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>

	body { display: flex; flex-direction: column; min-height: 100vh; }
	.container { flex: 1; width: 100%; }

	.page-title { font-size: 26px; font-weight: 800; }
	.page-desc { color: var(--text-muted); margin-bottom: 24px; }
	.num-box { width: 23.5%; display: inline-block; margin-bottom: 20px; margin-right: 1%; }
	.num-label { color: var(--text-muted); font-size: 14px; }
	.num-value { font-size: 28px; font-weight: 800; color: var(--primary-blue); }
	.chart-box { margin-bottom: 20px; }
	.chart-box h3 { font-size: 18px; margin-bottom: 14px; }
	.empty { color: var(--text-muted); padding: 30px; text-align: center; }
</style>
</head>
<body>

<%@include file="/common/header.jsp"%>

<div class="container">
	<h2 class="page-title">견적·주문 통계</h2>
	<p class="page-desc">회원들이 저장한 견적서와 주문을 기준으로 집계합니다.</p>

	<!-- 견적서 수, 견적 금액, 주문 건수, 주문 매출 -->
	<div class="card num-box">
		<div class="num-label">저장된 견적서</div>
		<div class="num-value"><%=df.format(estCount) %>건</div>
	</div>
	<div class="card num-box">
		<div class="num-label">전체 견적 금액</div>
		<div class="num-value"><%=df.format(estTotal) %>원</div>
	</div>
	<div class="card num-box">
		<div class="num-label">주문 건수</div>
		<div class="num-value"><%=df.format(orderCount) %>건</div>
	</div>
	<div class="card num-box">
		<div class="num-label">주문 매출</div>
		<div class="num-value"><%=df.format(orderTotal) %>원</div>
	</div>

	<div class="card chart-box">
		<!-- 인기 부품 TOP 10 -->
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

	<div class="card chart-box">
		<!-- 카테고리별 견적 금액 -->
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

	<div class="card chart-box">
		<!-- 카테고리별 주문 매출 -->
		<h3>카테고리별 주문 매출</h3>
<%
	if(salesList.size() == 0){
%>
		<div class="empty">아직 주문이 없습니다.</div>
<%
	}else{
%>
		<canvas id="salesChart" height="110"></canvas>
<%
	}
%>
	</div>
</div>

<script type="text/javascript">
<%
	if(topList.size() > 0){
%>
	// 인기 부품 차트
	new Chart(document.getElementById("topChart"), {
		type: "bar",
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
				backgroundColor: "#1da1f2"
			}]
		},
		options: {
			indexAxis: "y"
		}
	});
<%
	}

	if(cateList.size() > 0){
%>
	// 카테고리별 견적 금액 차트
	new Chart(document.getElementById("cateChart"), {
		type: "bar",
		data: {
			labels: [
			<%
				for(StatBean sb : cateList){
					String name = sb.getLabel();
					if(name.equals("OPTION")){
						name = "조립옵션";
					}else{
						name = name.toUpperCase();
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
				backgroundColor: "#00d2ff"
			}]
		}
	});
<%
	}

	if(salesList.size() > 0){
%>
	// 카테고리별 주문 매출 차트
	new Chart(document.getElementById("salesChart"), {
		type: "bar",
		data: {
			labels: [
			<%
				for(StatBean sb : salesList){
					String name = sb.getLabel();
					if(name.equals("OPTION")){
						name = "조립옵션";
					}else{
						name = name.toUpperCase();
					}
			%>
				"<%=name %>",
			<% } %>
			],
			datasets: [{
				label: "주문 매출(원)",
				data: [
				<% for(StatBean sb : salesList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#3b82f6"
			}]
		}
	});
<%
	}
%>
</script>

<%@include file="/common/footer.jsp"%>

</body>
</html>
