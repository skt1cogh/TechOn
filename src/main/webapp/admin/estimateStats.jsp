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
<title>TechOn - 견적·주문 통계</title>

<%@ include file="admin_header.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
	.stat-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 22px; }
	.stat-card { background-color: #ffffff; border: 1px solid #e5e8f0; border-radius: 4px; padding: 20px 22px; }
	.stat-label { font-size: 13px; font-weight: 600; color: #6b7280; margin-bottom: 6px; }
	.stat-value { font-size: 26px; font-weight: 800; color: #1668ff; }
	.chart-card { background-color: #ffffff; border: 1px solid #e5e8f0; border-radius: 4px; padding: 22px 24px; margin-bottom: 22px; }
	.chart-card h3 { font-size: 16px; font-weight: 700; color: #111827; margin-bottom: 14px; }
	.chart-empty { color: #9ca3af; font-size: 14px; padding: 40px 0; text-align: center; }
	.page-desc { font-size: 13px; color: #6b7280; margin: -12px 0 20px; }
</style>

<body>

<div class="admin-container">
	<main class="admin-main">
		<div class="content-body">

			<div class="page-header">
				<h1 class="page-title">견적·주문 통계</h1>
			</div>
			<p class="page-desc">회원들이 저장한 견적서와 주문을 기준으로 집계합니다. (취소된 주문은 빼고 계산)</p>

			<!-- 견적서 수, 견적 금액, 주문 건수, 주문 매출 -->
			<div class="stat-grid">
				<div class="stat-card">
					<div class="stat-label">저장된 견적서</div>
					<div class="stat-value"><%=df.format(estCount) %>건</div>
				</div>
				<div class="stat-card">
					<div class="stat-label">전체 견적 금액</div>
					<div class="stat-value"><%=df.format(estTotal) %>원</div>
				</div>
				<div class="stat-card">
					<div class="stat-label">주문 건수</div>
					<div class="stat-value"><%=df.format(orderCount) %>건</div>
				</div>
				<div class="stat-card">
					<div class="stat-label">주문 매출</div>
					<div class="stat-value"><%=df.format(orderTotal) %>원</div>
				</div>
			</div>

			<!-- 인기 부품 TOP 10 -->
			<div class="chart-card">
				<h3>인기 부품 TOP 10 (견적서에 담긴 수량)</h3>
<%
	if(topList.size() == 0){
%>
				<div class="chart-empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
				<canvas id="topChart" height="90"></canvas>
<%
	}
%>
			</div>

			<!-- 카테고리별 견적 금액 -->
			<div class="chart-card">
				<h3>카테고리별 견적 금액</h3>
<%
	if(cateList.size() == 0){
%>
				<div class="chart-empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
				<canvas id="cateChart" height="90"></canvas>
<%
	}
%>
			</div>

			<!-- 카테고리별 주문 매출 -->
			<div class="chart-card">
				<h3>카테고리별 주문 매출</h3>
<%
	if(salesList.size() == 0){
%>
				<div class="chart-empty">아직 주문이 없습니다.</div>
<%
	}else{
%>
				<canvas id="salesChart" height="90"></canvas>
<%
	}
%>
			</div>

		</div>
	</main>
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
				backgroundColor: "#1668ff"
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
				backgroundColor: "#8094b7"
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

</body>
</html>
