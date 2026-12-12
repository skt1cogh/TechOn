<%@page import="java.text.DecimalFormat"%>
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
	int rental_num = Integer.parseInt(request.getParameter("rental_num"));

	RentalDao rdao = RentalDao.getInstance();
	RentalBean rb = rdao.selectByRentalNum(rental_num);

	if(rb == null || rb.getMem_num() != mem_num){
%>
	<script type="text/javascript">
		alert("본인의 대여 신청서만 볼 수 있습니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	RentalBean pb = rdao.selectByProdNum(rb.getRental_prod_num());
	int days = rdao.getDays(rb.getStart_date(), rb.getEnd_date());

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};
	String catName = rb.getCategory_code();
	for(int i=0; i<category.length; i++){
		if(category[i].equals(rb.getCategory_code())){
			catName = categoryName[i];
		}
	}

	String status = rb.getRental_status();
	String statusClass = "completed";
	if(status.equals("신청완료")){
		statusClass = "waiting";
	}else if(status.equals("대여중")){
		statusClass = "renting";
	}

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
<title>TechOn - 대여 신청서</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function noteCheck(){
		return confirm("요청사항을 수정하시겠습니까?");
	}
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
	<h1>대여 신청서</h1>
	<p class="page-desc">신청하신 대여 내용을 확인하세요.</p>

	<div class="rental-card view-paper">
		<table class="view-head">
			<tr>
				<td>신청 번호 <b><%=rb.getRental_num()%></b></td>
				<td>신청일 <b><%=rb.getReg_date()%></b></td>
				<td align="right"><span class="rental-status <%=statusClass%>"><%=status%></span></td>
			</tr>
		</table>

		<h2 class="view-title">신청자 정보</h2>
		<table class="detail-table">
			<tr><th>이름</th><td><%=rb.getName()%></td></tr>
			<tr><th>연락처</th><td><%=rb.getPhone()%></td></tr>
			<tr><th>이메일</th><td><%=rb.getEmail()%></td></tr>
			<tr><th>주소</th><td><%=rb.getAddress()%></td></tr>
		</table>

		<h2 class="view-title">대여 상품</h2>
		<table class="view-prod">
			<tr>
				<td class="view-img">
				<%
					if(pb != null && pb.getRental_img() != null){
				%>
					<img src="<%=request.getContextPath()%>/images/<%=pb.getRental_img()%>">
				<%
					}else{
						out.print("<span class='view-noimg'>사진 없음</span>");
					}
				%>
				</td>
				<td>
					<p class="view-cat"><%=catName%></p>
					<p class="detail-model"><%=rb.getModel_name()%></p>
				<%
					if(pb != null && pb.getRental_detail() != null){
				%>
					<p class="view-spec"><%=pb.getRental_detail()%></p>
				<%
					}
				%>
				</td>
			</tr>
		</table>

		<h2 class="view-title">대여 정보</h2>
		<table class="detail-table">
		<%
			if(pb != null){
		%>
			<tr><th>일일 대여료</th><td><%=df.format(pb.getDay_price())%>원</td></tr>
		<%
			}
		%>
			<tr><th>대여 기간</th><td><%=rb.getStart_date()%> ~ <%=rb.getEnd_date()%></td></tr>
			<tr><th>대여 일수</th><td><%=days%>일</td></tr>
			<tr><th>대여 방법</th><td><%=rb.getRental_method()%></td></tr>
		</table>

		<div class="detail-note">
			<b>요청사항</b>
		<%
			if(status.equals("신청완료")){
				String editNote = rb.getRental_note();
				if(editNote == null){
					editNote = "";
				}
		%>
			<form name="noteForm" method="post" action="rentalNoteUpdatePro.jsp" onsubmit="return noteCheck()">
				<input type="hidden" name="rental_num" value="<%=rb.getRental_num()%>">
				<textarea name="rental_note" rows="4" maxlength="160"><%=editNote%></textarea>
				<p class="field-help">신청완료 상태에서만 수정할 수 있습니다.</p>
				<div class="button-row">
					<input type="submit" class="btn-small btn-view" value="요청사항 수정">
				</div>
			</form>
		<%
			}else{
		%>
			<p><%=note%></p>
		<%
			}
		%>
		</div>

		<div class="detail-total">
			<span>총 대여 비용</span><strong><%=df.format(rb.getRental_cost())%>원</strong>
		</div>
	</div>

	<div class="button-row">
		<input type="button" class="rental-btn btn-outline" value="목록으로" onclick="location.href='list.jsp'">
	<%
		if(status.equals("신청완료")){
	%>
		<input type="button" class="rental-btn btn-cancel" value="신청 취소" onclick="checkCancel('<%=rb.getRental_num()%>')">
	<%
		}
		if("결제 완료".equals(status)){
	%>
		<input type="button" class="btn-small" value="결제 완료" disabled>
	<%
		}else if("신청완료".equals(status)){
	%>
		<input type="button" class="rental-btn" value="결제하기" onclick="goPay('<%=rb.getRental_num()%>')">
	<%
		}
	%>
	</div>
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>