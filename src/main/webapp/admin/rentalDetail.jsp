<%@page import="java.text.DecimalFormat"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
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

	int rental_num = Integer.parseInt(request.getParameter("rental_num"));

	RentalDao rdao = RentalDao.getInstance();
	RentalBean rb = rdao.selectByRentalNum(rental_num);

	String note = rb.getRental_note();
	if(note == null || note.equals("")){
		note = "없음";
	}

	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 신청 상세</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental_admin.css">
<script type="text/javascript">
	function changeStatus(rental_status){
		var answer = confirm("대여 상태를 '" + rental_status + "'(으)로 변경하시겠습니까?");
		if(answer){
			document.statusForm.rental_status.value = rental_status;
			document.statusForm.submit();
		}
	}
</script>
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

		<div class="rental-card">
			<h2>신청 상세정보</h2>
			<p class="detail-model"><%=rb.getModel_name()%></p>
			<table class="detail-table">
				<tr><th>신청 번호</th><td><%=rb.getRental_num()%></td></tr>
				<tr><th>신청일</th><td><%=rb.getReg_date()%></td></tr>
				<tr><th>회원 이름</th><td><%=rb.getName()%></td></tr>
				<tr><th>회원 연락처</th><td><%=rb.getPhone()%></td></tr>
				<tr><th>회원 이메일</th><td><%=rb.getEmail()%></td></tr>
				<tr><th>회원 주소</th><td><%=rb.getAddress()%></td></tr>
				<tr><th>대여 기간</th><td><%=rb.getStart_date()%> ~ <%=rb.getEnd_date()%></td></tr>
				<tr><th>대여 방법</th><td><%=rb.getRental_method()%></td></tr>
				<tr><th>진행 상태</th><td><%=rb.getRental_status()%></td></tr>
			</table>
			<div class="detail-note">
				<b>요청사항</b>
				<p><%=note%></p>
			</div>
			<div class="detail-total">
				<span>총 대여 비용</span><strong><%=df.format(rb.getRental_cost())%>원</strong>
			</div>

			<div class="button-row">
				<input type="button" class="btn-outline" value="목록으로" onclick="location.href='rentalList.jsp'">
			<%
				String now = rb.getRental_status();
				if(now.equals("신청완료")){
			%>
				<input type="button" class="btn-outline" value="신청 취소" onclick="changeStatus('취소')">
				<input type="button" class="rental-btn" value="대여 승인" onclick="changeStatus('대여중')">
			<%
				}else if(now.equals("대여중")){
			%>
				<input type="button" class="btn-outline" value="승인 취소" onclick="changeStatus('신청완료')">
				<input type="button" class="rental-btn" value="반납 완료 처리" onclick="changeStatus('반납완료')">
			<%
				}else if(now.equals("반납완료")){
			%>
				<input type="button" class="btn-outline" value="반납 취소" onclick="changeStatus('대여중')">
			<%
				}else if(now.equals("취소")){
			%>
				<input type="button" class="btn-outline" value="신청 복구" onclick="changeStatus('신청완료')">
			<%
				}
			%>
			</div>
		</div>

		<form name="statusForm" method="post" action="rentalStatusPro.jsp">
			<input type="hidden" name="rental_num" value="<%=rb.getRental_num()%>">
			<input type="hidden" name="rental_status">
		</form>
	</div>

	<%@ include file="/common/footer.jsp" %>
</body>
</html>
