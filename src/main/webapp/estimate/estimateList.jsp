<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 내 견적서 목록 --%>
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

	EstimateDao edao = EstimateDao.getInstance();
	ArrayList<EstimateBean> lists = edao.getEstimateList(mem_num);

	DecimalFormat df = new DecimalFormat("###,###");
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<script type="text/javascript">
	// 삭제 확인
	function checkDel(est_num){
		var answer = confirm('이 견적서를 삭제할까요?');
		if(answer){
			location.href = "estimateDelPro.jsp?est_num=" + est_num;
		}
	}
</script>

	<h2 class="page-title">내 견적서</h2>
	<p class="page-desc">저장한 견적서 목록입니다. 제목을 누르면 상세 내용을 볼 수 있어요.</p>

	<div class="card">
		<table class="cart-table">
			<tr>
				<th>번호</th>
				<th>제목</th>
				<th>총 금액</th>
				<th>저장일</th>
				<th>삭제</th>
			</tr>
<%
	if(lists.size() == 0){
%>
			<tr>
				<td colspan="5">저장한 견적서가 없습니다.</td>
			</tr>
<%
	}else{
		for(EstimateBean eb : lists){
%>
			<tr>
				<td><%=eb.getEst_num() %></td>
				<td class="name">
					<a href="estimateDetail.jsp?est_num=<%=eb.getEst_num() %>" class="link-title">
						<%=eb.getEst_title() %>
					</a>
				</td>
				<td class="money"><b><%=df.format(eb.getTotal_price()) %>원</b></td>
				<td><%=sdf.format(eb.getReg_date()) %></td>
				<td>
					<a href="javascript:checkDel('<%=eb.getEst_num() %>')" class="link-delete">삭제</a>
				</td>
			</tr>
<%
		}
	}
%>
		</table>
	</div>

	<div class="btn-area">
		<a href="cartList.jsp" class="btn-outline">장바구니로 가기</a>
	</div>

<%@include file="mypage_bottom.jsp"%>
