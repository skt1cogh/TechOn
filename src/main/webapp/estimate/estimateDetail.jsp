<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.EstimateItemBean"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@include file="estimate_top.jsp"%>
<%
	int est_num = Integer.parseInt(request.getParameter("est_num"));

	EstimateDao edao = EstimateDao.getInstance();
	EstimateBean eb = edao.getEstimate(est_num);                       // 견적서 정보
	ArrayList<EstimateItemBean> items = edao.getEstimateDetail(est_num); // 품목들

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

	if(eb == null){ // 없는 견적서 번호
%>
		<script type="text/javascript">
			alert('없는 견적서입니다.');
			location.href = "estimateList.jsp";
		</script>
<%
		return;
	}

	int partsTotal = 0;
	int optionTotal = 0;
%>
<script type="text/javascript">
	function checkDel(est_num){
		var answer = confirm('이 견적서를 삭제할까요?');
		if(answer){
			location.href = "estimateDelPro.jsp?est_num=" + est_num;
		}
	}
</script>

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
		int price = ib.getUnit_price() * ib.getQty(); // 금액 = 저장할 때의 단가 * 수량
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
	}//for
%>
		</table>
	</div>

	<!-- 합계 -->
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

	<div class="btn-area">
		<a href="estimateList.jsp" class="btn-outline">목록으로</a>
		<input type="button" value="삭제" class="btn-outline" onclick="checkDel('<%=eb.getEst_num() %>')">
	</div>

<%@include file="estimate_bottom.jsp"%>
