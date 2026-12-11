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


	// 페이징
	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null){
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	OrderDao odao = OrderDao.getInstance();
	int count = odao.getMyOrderCount(mem_num);
	ArrayList<OrderBean> lists = odao.getMyOrderList(mem_num, startRow, endRow);

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<style>
	.badge-cancel { display: inline-block; padding: 2px 10px; border-radius: 20px; font-size: 12px;
		font-weight: 700; background-color: #fdecec; color: #e03131; }
	.type-badge { display: inline-block; padding: 2px 9px; border-radius: 6px; font-size: 12px;
		font-weight: 700; background-color: #f1f3f5; color: #343a40; }
	.type-rental { background-color: #e7f5ff; color: #1971c2; }
	.type-repair { background-color: #fff4e6; color: #d9480f; }
	.type-product { background-color: #ebfbee; color: #2b8a3e; }
</style>
	<h2 class="page-title">주문 내역</h2>
	<p class="page-desc">주문 <%=count %>건 · 주문 번호를 누르면 주문 상품과 배송 정보를 볼 수 있어요.</p>

	<div class="card">
		<table class="cart-table">
			<tr>
				<th>주문 번호</th>
				<th>주문 종류</th>
				<th>받는 분</th>
				<th>결제 금액</th>
				<th>주문일</th>
				<th>상태</th>
			</tr>
<%
	if(lists.size() == 0){
%>
			<tr>
				<td colspan="6">주문 내역이 없습니다.</td>
			</tr>
<%
	}else{
		for(OrderBean ob : lists){
			String orderType = ob.getOrder_type() != null ? ob.getOrder_type().trim() : "";
			String typeLabel = "상품 주문";
			String typeClass = "type-product";

			if("대여".equals(orderType)){
				typeLabel = "대여";
				typeClass = "type-rental";
			}else if("수리".equals(orderType)){
				typeLabel = "수리";
				typeClass = "type-repair";
			}
%>
			<tr>
				<td>
					<a href="orderDetail.jsp?order_num=<%=ob.getOrder_num() %>" class="link-title">
						<%=ob.getOrder_num() %>
					</a>
				</td>
				<td><span class="type-badge <%=typeClass %>"><%=typeLabel %></span></td>
				<td><%=ob.getReceiver() %></td>
				<td class="money"><b><%=df.format(ob.getTotal_price()) %>원</b></td>
				<td><%=sdf.format(ob.getOrder_date()) %></td>
				<td>
				<%
					if(ob.getOrder_status().equals("주문취소")){
				%>
						<span class="badge-cancel">주문취소</span>
				<%
					}else{
				%>
						<span class="badge"><%=ob.getOrder_status() %></span>
				<%
					}
				%>
				</td>
			</tr>
<%
		}
	}
%>
		</table>
	</div>

<%
	if(count > 0){
		int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
		int pageBlock = 10;
		int startPage = ((currentPage - 1) / pageBlock * pageBlock) + 1;
		int endPage = startPage + pageBlock - 1;

		if(endPage > pageCount){
			endPage = pageCount;
		}
%>
	<div class="paging">
<%
		if(startPage > 10){
%>
		<a href="orderList.jsp?pageNum=<%=startPage - 10 %>">이전</a>
<%
		}

		for(int i = startPage; i <= endPage; i++){
%>
		<a href="orderList.jsp?pageNum=<%=i %>" class="<%= i == currentPage ? "on" : "" %>"><%=i %></a>
<%
		}

		if(endPage < pageCount){
%>
		<a href="orderList.jsp?pageNum=<%=startPage + 10 %>">다음</a>
<%
		}
%>
	</div>
<%
	}
%>

<%@include file="mypage_bottom.jsp"%>