<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.StatBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@page import="estimate.OrderDao"%>
<%@page import="product.ProductBean"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 관리자 견적·주문 통계 --%>

<%
    // 관리자 확인
    String memRole = (String) session.getAttribute("mem_role");
    if (memRole == null || !"ADMIN".equalsIgnoreCase(memRole.trim())) {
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
	ArrayList<StatBean> dailyList = odao.getDailySales();
	ArrayList<StatBean> topSalesList = odao.getTopSales();
	int orderCount = odao.getOrderCount();
	int orderTotal = odao.getOrderTotal();

	// 재고 부족 기준 (이 개수 이하)
	int lowLimit = 5;
	ArrayList<ProductBean> lowList = odao.getLowStock(lowLimit);

	// 최근 7일 매출 합계
	int weekTotal = 0;
	for(StatBean sb : dailyList){
		weekTotal += sb.getValue();
	}

	DecimalFormat df = new DecimalFormat("###,##0");
%>

<title>TechOn - 견적·주문 통계</title>

<%@ include file="admin_header.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
	.page-desc { font-size: 13px; color: #6b7280; margin: -12px 0 22px; }

	/* 숫자 카드 */
	.stat-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 14px; margin-bottom: 22px; }
	.stat-card { background-color: #ffffff; border: 1px solid #e5e8f0; border-left: 4px solid #1668ff;
		border-radius: 6px; padding: 18px 20px; }
	.stat-card.gray { border-left-color: #8094b7; }
	.stat-card.green { border-left-color: #22c55e; }
	.stat-card.orange { border-left-color: #f59e0b; }
	.stat-card.red { border-left-color: #ef4444; }
	.stat-label { font-size: 13px; font-weight: 600; color: #6b7280; margin-bottom: 6px; }
	.stat-value { font-size: 24px; font-weight: 800; color: #111827; }
	.stat-value small { font-size: 14px; font-weight: 600; color: #6b7280; margin-left: 2px; }

	/* 차트 카드 */
	.chart-row { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin-bottom: 18px; }
	.chart-card { background-color: #ffffff; border: 1px solid #e5e8f0; border-radius: 6px; padding: 20px 22px; margin-bottom: 18px; }
	.chart-row .chart-card { margin-bottom: 0; }
	.chart-head { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 4px; }
	.chart-head h3 { font-size: 16px; font-weight: 700; color: #111827; }
	.chart-head span { font-size: 12px; color: #9ca3af; }
	.chart-sub { font-size: 12px; color: #6b7280; margin-bottom: 14px; }
	.chart-box { position: relative; width: 100%; }
	.chart-empty { color: #9ca3af; font-size: 14px; padding: 50px 0; text-align: center; }

	/* 재고 부족 표 */
	.low-wrap { max-height: 360px; overflow-y: auto; border: 1px solid #eef1f6; border-radius: 4px; }
	.low-table { width: 100%; border-collapse: collapse; font-size: 13px; text-align: center; }
	.low-table th { position: sticky; top: 0; background-color: #f8fafc; padding: 11px 8px;
		border-bottom: 1px solid #e5e8f0; color: #374151; font-weight: 700; }
	.low-table td { padding: 11px 8px; border-bottom: 1px solid #f1f3f7; color: #4b5563; }
	.low-table td.name { text-align: left; }
	.low-table td.name a { color: #111827; font-weight: 600; }
	.low-table td.name a:hover { color: #1668ff; text-decoration: underline; }
	.low-table tr:hover td { background-color: #f9fbff; }
	.stock-badge { display: inline-block; min-width: 44px; padding: 3px 8px; border-radius: 3px;
		font-size: 12px; font-weight: 700; border: 1px solid; background-color: #ffffff; }
	.stock-zero { color: #ef4444; border-color: #ef4444; }
	.stock-low { color: #f59e0b; border-color: #f59e0b; }
</style>

<body>

<div class="admin-container">
	<main class="admin-main">
		<div class="content-body">

			<div class="page-header">
				<h1 class="page-title">견적·주문 통계</h1>
			</div>
			<p class="page-desc">회원들이 저장한 견적서와 주문을 기준으로 집계합니다. (취소된 주문은 빼고 계산)</p>

			<!-- 숫자 카드 -->
			<div class="stat-grid">
				<div class="stat-card">
					<div class="stat-label">최근 7일 매출</div>
					<div class="stat-value"><%=df.format(weekTotal) %><small>원</small></div>
				</div>
				<div class="stat-card green">
					<div class="stat-label">전체 주문 매출</div>
					<div class="stat-value"><%=df.format(orderTotal) %><small>원</small></div>
				</div>
				<div class="stat-card green">
					<div class="stat-label">주문 건수</div>
					<div class="stat-value"><%=df.format(orderCount) %><small>건</small></div>
				</div>
				<div class="stat-card gray">
					<div class="stat-label">저장된 견적서</div>
					<div class="stat-value"><%=df.format(estCount) %><small>건</small></div>
				</div>
				<div class="stat-card <%= lowList.size() > 0 ? "red" : "gray" %>">
					<div class="stat-label">재고 부족 상품</div>
					<div class="stat-value"><%=lowList.size() %><small>개</small></div>
				</div>
			</div>

			<!-- 최근 7일 매출 -->
			<div class="chart-card">
				<div class="chart-head">
					<h3>최근 7일 매출</h3>
					<span>단위: 원</span>
				</div>
				<p class="chart-sub">날짜별 주문 매출입니다. 주문이 없는 날은 0원으로 표시됩니다.</p>
				<div class="chart-box" style="height: 280px;">
					<canvas id="dailyChart"></canvas>
				</div>
			</div>

			<!-- 인기 TOP 10 비교 -->
			<div class="chart-row">
				<div class="chart-card">
					<div class="chart-head">
						<h3>견적 인기 TOP 10</h3>
						<span>단위: 개</span>
					</div>
					<p class="chart-sub">견적서에 많이 담긴 상품</p>
<%
	if(topList.size() == 0){
%>
					<div class="chart-empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
					<div class="chart-box" style="height: <%=topList.size() * 34 + 50 %>px;">
						<canvas id="topChart"></canvas>
					</div>
<%
	}
%>
				</div>

				<div class="chart-card">
					<div class="chart-head">
						<h3>실제 판매 TOP 10</h3>
						<span>단위: 개</span>
					</div>
					<p class="chart-sub">실제로 주문된 수량이 많은 상품</p>
<%
	if(topSalesList.size() == 0){
%>
					<div class="chart-empty">아직 주문이 없습니다.</div>
<%
	}else{
%>
					<div class="chart-box" style="height: <%=topSalesList.size() * 34 + 50 %>px;">
						<canvas id="topSalesChart"></canvas>
					</div>
<%
	}
%>
				</div>
			</div>

			<!-- 카테고리별 -->
			<div class="chart-row">
				<div class="chart-card">
					<div class="chart-head">
						<h3>카테고리별 견적 금액</h3>
						<span>단위: 원</span>
					</div>
					<p class="chart-sub">견적서에 담긴 금액 합계</p>
<%
	if(cateList.size() == 0){
%>
					<div class="chart-empty">아직 저장된 견적서가 없습니다.</div>
<%
	}else{
%>
					<div class="chart-box" style="height: <%=cateList.size() * 34 + 50 %>px;">
						<canvas id="cateChart"></canvas>
					</div>
<%
	}
%>
				</div>

				<div class="chart-card">
					<div class="chart-head">
						<h3>카테고리별 주문 매출</h3>
						<span>단위: 원</span>
					</div>
					<p class="chart-sub">실제 주문된 금액 합계</p>
<%
	if(salesList.size() == 0){
%>
					<div class="chart-empty">아직 주문이 없습니다.</div>
<%
	}else{
%>
					<div class="chart-box" style="height: <%=salesList.size() * 34 + 50 %>px;">
						<canvas id="salesChart"></canvas>
					</div>
<%
	}
%>
				</div>
			</div>

			<!-- 재고 부족 상품 -->
			<div class="chart-card">
				<div class="chart-head">
					<h3>재고 부족 상품</h3>
					<span>판매중 · 재고 <%=lowLimit %>개 이하</span>
				</div>
				<p class="chart-sub">상품명을 누르면 상품 상세 화면에서 재고를 수정할 수 있습니다.</p>
<%
	if(lowList.size() == 0){
%>
				<div class="chart-empty">재고가 부족한 상품이 없습니다.</div>
<%
	}else{
%>
				<div class="low-wrap">
					<table class="low-table">
						<tr>
							<th width="10%">상품번호</th>
							<th width="14%">카테고리</th>
							<th width="44%">상품명</th>
							<th width="18%">제조사</th>
							<th width="14%">남은 재고</th>
						</tr>
<%
		for(ProductBean pb : lowList){
%>
						<tr>
							<td><%=pb.getProd_num() %></td>
							<td><%=pb.getCategory_code().toUpperCase() %></td>
							<td class="name">
								<a href="<%=request.getContextPath()%>/admin/product_detail.jsp?prod_num=<%=pb.getProd_num() %>">
									<%=pb.getProd_name() %>
								</a>
							</td>
							<td><%=pb.getCompany() %></td>
							<td>
								<span class="stock-badge <%= pb.getStock() == 0 ? "stock-zero" : "stock-low" %>">
									<%=pb.getStock() %>개
								</span>
							</td>
						</tr>
<%
		}
%>
					</table>
				</div>
<%
	}
%>
			</div>

		</div>
	</main>
</div>

<script type="text/javascript">
	// 숫자에 콤마 붙이기
	function comma(num){
		return Number(num).toLocaleString();
	}

	// 긴 상품명은 줄여서 보여주기 (마우스 올리면 전체 이름)
	function shortName(name){
		if(name.length > 16){
			return name.substring(0, 16) + "…";
		}
		return name;
	}

	// 가로 막대 차트 공통 설정
	function barOptions(unit){
		return {
			indexAxis: "y",
			maintainAspectRatio: false,
			plugins: {
				legend: { display: false },
				tooltip: {
					callbacks: {
						title: function(items){ return items[0].label; },
						label: function(item){ return " " + comma(item.parsed.x) + unit; }
					}
				}
			},
			scales: {
				x: { beginAtZero: true, grid: { color: "#f1f3f7" },
					ticks: { callback: function(v){ return comma(v); } } },
				y: { grid: { display: false },
					ticks: { callback: function(v){ return shortName(this.getLabelForValue(v)); } } }
			}
		};
	}

	// 최근 7일 매출 차트
	new Chart(document.getElementById("dailyChart"), {
		type: "line",
		data: {
			labels: [
			<% for(StatBean sb : dailyList){ %>
				"<%=sb.getLabel() %>",
			<% } %>
			],
			datasets: [{
				label: "매출(원)",
				data: [
				<% for(StatBean sb : dailyList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				borderColor: "#1668ff",
				backgroundColor: "rgba(22, 104, 255, 0.08)",
				fill: true,
				tension: 0.3,
				pointRadius: 5,
				pointBackgroundColor: "#1668ff"
			}]
		},
		options: {
			maintainAspectRatio: false,
			plugins: {
				legend: { display: false },
				tooltip: {
					callbacks: {
						label: function(item){ return " " + comma(item.parsed.y) + "원"; }
					}
				}
			},
			scales: {
				y: { beginAtZero: true, grid: { color: "#f1f3f7" },
					ticks: { callback: function(v){ return comma(v); } } },
				x: { grid: { display: false } }
			}
		}
	});

<%
	if(topList.size() > 0){
%>
	// 견적 인기 TOP 10
	new Chart(document.getElementById("topChart"), {
		type: "bar",
		data: {
			labels: [
			<% for(StatBean sb : topList){ %>
				"<%=sb.getLabel().replace("\"", "\\\"") %>",
			<% } %>
			],
			datasets: [{
				data: [
				<% for(StatBean sb : topList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#8094b7",
				borderRadius: 4,
				barThickness: 18
			}]
		},
		options: barOptions("개")
	});
<%
	}

	if(topSalesList.size() > 0){
%>
	// 실제 판매 TOP 10
	new Chart(document.getElementById("topSalesChart"), {
		type: "bar",
		data: {
			labels: [
			<% for(StatBean sb : topSalesList){ %>
				"<%=sb.getLabel().replace("\"", "\\\"") %>",
			<% } %>
			],
			datasets: [{
				data: [
				<% for(StatBean sb : topSalesList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#1668ff",
				borderRadius: 4,
				barThickness: 18
			}]
		},
		options: barOptions("개")
	});
<%
	}

	if(cateList.size() > 0){
%>
	// 카테고리별 견적 금액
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
				data: [
				<% for(StatBean sb : cateList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#8094b7",
				borderRadius: 4,
				barThickness: 18
			}]
		},
		options: barOptions("원")
	});
<%
	}

	if(salesList.size() > 0){
%>
	// 카테고리별 주문 매출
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
				data: [
				<% for(StatBean sb : salesList){ %>
					<%=sb.getValue() %>,
				<% } %>
				],
				backgroundColor: "#22c55e",
				borderRadius: 4,
				barThickness: 18
			}]
		},
		options: barOptions("원")
	});
<%
	}
%>
</script>

</body>
</html>
