<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.EstimateItemBean"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 견적서 상세 --%>
<%@include file="mypage_top.jsp"%>
<%
	int est_num = Integer.parseInt(request.getParameter("est_num"));

	EstimateDao edao = EstimateDao.getInstance();
	EstimateBean eb = edao.getEstimate(est_num);
	ArrayList<EstimateItemBean> items = edao.getEstimateDetail(est_num);

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

	if(eb == null){
%>
		<script type="text/javascript">
			alert('없는 견적서입니다.');
			location.href = "estimateList.jsp";
		</script>
<%
		return;
	}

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
	if(eb.getMem_num() != mem_num){
%>
		<script type="text/javascript">
			alert('본인의 견적서만 볼 수 있습니다.');
			location.href = "estimateList.jsp";
		</script>
<%
		return;
	}

	int partsTotal = 0;
	int optionTotal = 0;
%>
<script src="https://cdn.jsdelivr.net/npm/html2canvas@1.4.1/dist/html2canvas.min.js"></script>
<script type="text/javascript">
	// 삭제 확인
	function checkDel(est_num){
		var answer = confirm('이 견적서를 삭제할까요?');
		if(answer){
			location.href = "estimateDelPro.jsp?est_num=" + est_num;
		}
	}

	// 견적서를 PNG 이미지로 저장
	function saveImage(est_num){
		html2canvas(document.getElementById("estimateArea")).then(function(canvas){
			var link = document.createElement("a");
			link.href = canvas.toDataURL("image/png");
			link.download = "견적서_" + est_num + ".png";
			link.click();
		});
	}

	// 장바구니에 다시 담기 확인
	function checkToCart(est_num){
		var answer = confirm('이 견적서의 상품을 장바구니에 다시 담을까요?\n지금 장바구니에 있는 상품에 더해서 담기고, 가격은 현재 가격으로 바뀝니다.');
		if(answer){
			location.href = "estimateToCart.jsp?est_num=" + est_num;
		}
	}
</script>

	<!-- 이미지로 저장할 부분 -->
	<div id="estimateArea" style="background-color: white; padding: 20px;">
	<h2 class="page-title"><%=eb.getEst_title() %></h2>
	<p class="page-desc">견적서 번호 <%=eb.getEst_num() %> · 저장일 <%=sdf.format(eb.getReg_date()) %></p>

	<div class="card">
		<table class="cart-table">
			<tr>
				<th>분류</th>
				<th>상품명</th>
				<th>제조사</th>
				<th>단가</th>
				<th>수량</th>
				<th>금액</th>
			</tr>
<%
	for(EstimateItemBean ib : items){
		int price = ib.getUnit_price() * ib.getQty();
%>
			<tr>
				<td>
				<%
					if(ib.getCategory_code().equals("OPTION")){
				%>
						<span class="badge-option">조립옵션</span>
				<%
					}else{
				%>
						<span class="badge"><%=ib.getCategory_code().toUpperCase() %></span>
				<%
					}
				%>
				</td>
				<td class="name"><%=ib.getProd_name() %></td>
				<td><%=ib.getCompany() %></td>
				<td class="money"><%=df.format(ib.getUnit_price()) %>원</td>
				<td><%=ib.getQty() %></td>
				<td class="money"><b><%=df.format(price) %>원</b></td>
			</tr>
<%
		if(ib.getCategory_code().equals("OPTION")){
			optionTotal += price;
		}else{
			partsTotal += price;
		}
	}
%>
		</table>
	</div>

	<div class="card total-box">
		<table width="100%">
			<tr>
				<td>부품 합계</td>
				<td align="right"><%=df.format(partsTotal) %>원</td>
			</tr>
			<tr>
				<td>조립 옵션 합계</td>
				<td align="right"><%=df.format(optionTotal) %>원</td>
			</tr>
			<tr>
				<td><b>총 견적 금액</b></td>
				<td align="right" class="total-price"><%=df.format(eb.getTotal_price()) %>원</td>
			</tr>
		</table>
	</div>
	</div>

<style>
	/* 인쇄할 때 견적서만 보이게 */
	@media print {
		.header_table, .footer-wrap, .mypage-menu, .btn-area { display: none !important; }
		.mypage { display: block; }
		body { background: white; }
	}
</style>
	<div class="btn-area">
		<a href="estimateList.jsp" class="btn-outline">목록으로</a>
		<input type="button" value="인쇄" class="btn-outline" onclick="window.print()">
		<input type="button" value="이미지 저장" class="btn-outline" onclick="saveImage('<%=eb.getEst_num() %>')">
		<input type="button" value="커뮤니티에 공유" class="btn-outline" onclick="location.href='<%=request.getContextPath()%>/community/writeForm.jsp?est_num=<%=eb.getEst_num() %>'">
		<input type="button" value="삭제" class="btn-outline" onclick="checkDel('<%=eb.getEst_num() %>')">
		<input type="button" value="장바구니에 다시 담기" class="btn-primary" onclick="checkToCart('<%=eb.getEst_num() %>')">
	</div>

<%@include file="mypage_bottom.jsp"%>
