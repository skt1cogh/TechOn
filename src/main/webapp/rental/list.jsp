<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	if(session.getAttribute("mem_num") == null){
%>
	<script type="text/javascript">
		alert("로그인 후 이용 가능합니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}

	int mem_num = (Integer)session.getAttribute("mem_num");

	RentalDao rdao = RentalDao.getInstance();
	ArrayList<RentalBean> lists = rdao.getRentalList(mem_num);

	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 내 대여 내역</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function checkCancel(rental_num){
		var answer = confirm("대여 신청을 취소하시겠습니까?");
		if(answer){
			location.href = "rentalCancelPro.jsp?rental_num=" + rental_num;
		}
	}
	function goPay(rental_num){
		location.href = "<%=request.getContextPath()%>/common/payForm.jsp?type=rental&rental_num=" + rental_num;
	}
</script>
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>

<div class="rental-container">
	<div class="sub-tab">
		<a href="rentalProduct.jsp">대여 상품</a>
		<a href="rental_main.jsp">대여 신청</a>
		<a class="on" href="list.jsp">내 대여 내역</a>
	</div>
	<h1>내 대여 내역</h1>
	<p class="page-desc">신청한 대여의 진행 상태를 확인하세요.</p>

	<div class="rental-card">
		<p class="list-count">총 <b><%=lists.size()%></b>건</p>
		<table class="rental-list-table">
			<tr>
				<th>번호</th>
				<th>모델명</th>
				<th>대여 기간</th>
				<th>방법</th>
				<th>총비용</th>
				<th>상태</th>
				<th>신청서</th>
				<th>신청 취소</th>
				<th>결제</th>
			</tr>
		<%
			if(lists.size() == 0){
				out.println("<tr><td colspan=9 class='empty-row'>신청한 대여 내역이 없습니다.</td></tr>");
			}else{
				for(RentalBean rb : lists){
					String status = rb.getRental_status() != null ? rb.getRental_status() : "";
					String statusClass = "completed";
					if(status.equals("신청완료")){
						statusClass = "waiting";
					}else if(status.equals("대여중")){
						statusClass = "renting";
					}
		%>
			<tr>
				<td><%=rb.getRental_num()%></td>
				<td><a class="model-link" href="rentalView.jsp?rental_num=<%=rb.getRental_num()%>"><%=rb.getModel_name()%></a></td>
				<td><%=rb.getStart_date()%><br>~ <%=rb.getEnd_date()%></td>
				<td><%=rb.getRental_method()%></td>
				<td><%=df.format(rb.getRental_cost())%>원</td>
				<td><span class="rental-status <%=statusClass%>"><%=status%></span></td>
				<td><input type="button" value="보기" class="btn-small btn-view" onclick="location.href='rentalView.jsp?rental_num=<%=rb.getRental_num()%>'"></td>
				<td>
				<%
					if(status.equals("신청완료")){
				%>
					<input type="button" value="취소" class="btn-small" onclick="checkCancel('<%=rb.getRental_num()%>')">
				<%
					}else{
						out.print("-");
					}
				%>
				</td>
				<td>
				<%
					if("결제 완료".equals(status)){
				%>
					<input type="button" value="결제 완료" class="btn-small" disabled>
				<%
					}else if("신청완료".equals(status)){
				%>
					<input type="button" value="결제하기" class="btn-small btn-view" onclick="goPay('<%=rb.getRental_num()%>')">
				<%
					}else{
						out.print("-");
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

	<div class="button-row">
		<a class="rental-btn" href="rental_main.jsp">대여 신청하기</a>
	</div>
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>