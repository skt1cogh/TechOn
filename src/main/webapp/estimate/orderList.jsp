<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.OrderBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.OrderDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 주문 내역 --%>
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

	OrderDao odao = OrderDao.getInstance();
	ArrayList<OrderBean> lists = odao.getOrderList(mem_num);

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
	<h2 class="page-title">주문 내역</h2>
	<p class="page-desc">주문한 내역입니다. 주문 번호를 누르면 주문 상품과 배송 정보를 볼 수 있어요.</p>

	<div class="card">
		<table class="cart-table">
			<tr>
				<th>주문 번호</th>
				<th>받는 분</th>
				<th>결제 금액</th>
				<th>주문일</th>
				<th>상태</th>
			</tr>
<%
	if(lists.size() == 0){
%>
			<tr>
				<td colspan="5">주문 내역이 없습니다.</td>
			</tr>
<%
	}else{
		for(OrderBean ob : lists){
%>
			<tr>
				<td>
					<a href="orderDetail.jsp?order_num=<%=ob.getOrder_num() %>" class="link-title">
						<%=ob.getOrder_num() %>
					</a>
				</td>
				<td><%=ob.getReceiver() %></td>
				<td class="money"><b><%=df.format(ob.getTotal_price()) %>원</b></td>
				<td><%=sdf.format(ob.getOrder_date()) %></td>
				<td><span class="badge"><%=ob.getOrder_status() %></span></td>
			</tr>
<%
		}
	}
%>
		</table>
	</div>

<%@include file="mypage_bottom.jsp"%>
