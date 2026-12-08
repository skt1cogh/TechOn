<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	// 관리자 확인 (수업 mall_top.jsp, 팀 loginPro.jsp 처럼 아이디가 admin인지)
	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null){
%>
	<script type="text/javascript">
		alert("로그인 후 이용 가능합니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}
	if(!mem_id.equals("admin")){
%>
	<script type="text/javascript">
		alert("관리자만 이용할 수 있습니다.");
		location.href="<%=request.getContextPath()%>/main.jsp";
	</script>
<%
		return;
	}
	RentalDao rdao = RentalDao.getInstance();

	// 상태 필터 (없으면 전체)
	String status = request.getParameter("status");
	if(status == null){
		status = "";
	}

	ArrayList<RentalBean> lists = rdao.getAllRental(status);

	String[] states = {"신청완료", "대여중", "반납완료", "취소"};
	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 관리</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental_admin.css">
</head>
<body>
	<table class="rental-admin-header" cellspacing="0">
		<tr>
			<td width="25%"><img src="<%=request.getContextPath()%>/images/techon_white.png" alt="TechOn"></td>
			<td width="50%" align="center" class="admin-title">대여 관리</td>
			<td width="25%" align="right"><a href="<%=request.getContextPath()%>/admin/admin_main.jsp">관리자 메인</a></td>
		</tr>
	</table>

	<div class="rental-container">
		<div class="sub-tab">
			<a class="on" href="rentalList.jsp">대여 신청 관리</a>
			<a href="rentalProductList.jsp">대여 상품 · 요금 관리</a>
		</div>

		<h1>대여 관리</h1>
		<p class="page-desc">신청 내역을 확인하고 대여 승인과 반납을 처리하세요.</p>

		<table class="stat-table">
			<tr>
				<td><div class="rental-card stat-card primary"><span>전체 신청</span><strong><%=rdao.getAllRental("").size()%>건</strong></div></td>
				<td><div class="rental-card stat-card"><span>신청완료</span><strong><%=rdao.getStatusCount("신청완료")%>건</strong></div></td>
				<td><div class="rental-card stat-card"><span>대여중</span><strong><%=rdao.getStatusCount("대여중")%>건</strong></div></td>
				<td><div class="rental-card stat-card"><span>반납완료</span><strong><%=rdao.getStatusCount("반납완료")%>건</strong></div></td>
			</tr>
		</table>

		<div class="filter-tabs">
			<a href="rentalList.jsp" <%if(status.equals("")){%> class="on" <%}%>>전체</a>
		<%
			for(int i=0; i<states.length; i++){
		%>
			<a href="rentalList.jsp?status=<%=states[i]%>" <%if(status.equals(states[i])){%> class="on" <%}%>><%=states[i]%></a>
		<%
			}//for
		%>
		</div>

		<div class="rental-card">
			<h2>대여 신청 내역</h2>
			<p class="section-desc">총 <%=lists.size()%>건 · 모델명을 누르면 상세정보를 확인할 수 있습니다.</p>
			<table class="rental-list-table">
				<tr>
					<th>번호</th>
					<th>신청자</th>
					<th>모델명</th>
					<th>대여 기간</th>
					<th>총비용</th>
					<th>상태</th>
				</tr>
			<%
				if(lists.size() == 0){
					out.println("<tr><td colspan=6>대여 신청 내역이 없습니다.</td></tr>");
				}else{
					for(RentalBean rb : lists){
						String statusClass = "completed"; // 반납완료, 취소
						if(rb.getRental_status().equals("신청완료")){
							statusClass = "waiting";
						}else if(rb.getRental_status().equals("대여중")){
							statusClass = "renting";
						}
			%>
				<tr>
					<td><%=rb.getRental_num()%></td>
					<td><%=rb.getName()%></td>
					<td><a class="model-link" href="rentalDetail.jsp?rental_num=<%=rb.getRental_num()%>"><%=rb.getModel_name()%></a></td>
					<td><%=rb.getStart_date()%><br>~ <%=rb.getEnd_date()%></td>
					<td><%=df.format(rb.getRental_cost())%>원</td>
					<td><span class="rental-status <%=statusClass%>"><%=rb.getRental_status()%></span></td>
				</tr>
			<%
					}//for
				}//else
			%>
			</table>
		</div>
	</div>

	<%@ include file="/common/footer.jsp" %>
</body>
</html>
