<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.OrderItemBean"%>
<%@page import="estimate.OrderBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.OrderDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 주문 상세 --%>
<%@include file="mypage_top.jsp"%>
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

	int order_num = Integer.parseInt(request.getParameter("order_num"));

	OrderDao odao = OrderDao.getInstance();
	OrderBean ob = odao.getOrder(order_num);
	ArrayList<OrderItemBean> items = odao.getOrderDetail(order_num);

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

	if(ob == null || ob.getMem_num() != mem_num){
%>
		<script type="text/javascript">
			alert('주문 내역을 찾을 수 없습니다.');
			location.href = "orderList.jsp";
		</script>
<%
		return;
	}
%>
<style>
	.info-table td { padding: 8px 6px; }
	.info-table .label { width: 110px; font-weight: 700; color: #495057; }
	.section-title { font-size: 18px; margin: 28px 0 12px; }
</style>
<script type="text/javascript">
	// 주문 취소 확인
	function checkCancel(order_num){
		var answer = confirm('이 주문을 취소할까요?\n대여 주문인 경우 대여 결제 내역에서 다시 결제할 수 있습니다.');
		if(answer){
			location.href = "orderCancelPro.jsp?order_num=" + order_num;
		}
	}
</script>

	<h2 class="page-title">주문 상세</h2>
	<p class="page-desc">주문 번호 <%=ob.getOrder_num() %> · 주문일 <%=sdf.format(ob.getOrder_date()) %> · <%=ob.getOrder_status() %></p>

	<!-- 주문 상품 -->
	<h3 class="section-title">주문 상품</h3>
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
	for(OrderItemBean ib : items){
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
	}
%>
		</table>
	</div>

	<!-- 배송 정보 -->
	<h3 class="section-title">배송 정보</h3>
	<div class="card">
		<table class="info-table" width="100%">
			<tr>
				<td class="label">받는 분</td>
				<td><%=ob.getReceiver() %></td>
			</tr>
			<tr>
				<td class="label">연락처</td>
				<td><%=ob.getPhone() %></td>
			</tr>
			<tr>
				<td class="label">배송 주소</td>
				<td><%=ob.getAddress() %></td>
			</tr>
		</table>
	</div>

	<div class="card total-box">
		<table width="100%">
			<tr>
				<td><b>총 결제 금액</b></td>
				<td align="right" class="total-price"><%=df.format(ob.getTotal_price()) %>원</td>
			</tr>
		</table>
	</div>

	<div class="btn-area">
		<a href="orderList.jsp" class="btn-outline big">목록으로</a>
	<%
		if("주문완료".equals(ob.getOrder_status())){
	%>
		<input type="button" value="주문 취소" class="btn-outline big" onclick="checkCancel('<%=ob.getOrder_num() %>')">
	<%
		}
	%>
	</div>

<%@include file="mypage_bottom.jsp"%>