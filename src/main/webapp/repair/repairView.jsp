<%@page import="java.text.DecimalFormat"%>
<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@page import="repair.RepairBean"%>
<%@page import="repair.RepairDao"%>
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
	int repair_num = Integer.parseInt(request.getParameter("repair_num"));

	RepairDao rpdao = RepairDao.getInstance();
	RepairBean rb = rpdao.selectByRepairNum(repair_num);

	if(rb == null || rb.getMem_num() != mem_num){
%>
	<script type="text/javascript">
		alert("본인의 수리 신청서만 볼 수 있습니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.selectMemberByNum(mem_num);

	String status = rb.getRepair_status();
	String statusClass = "completed";
	if(status.equals("접수대기") || status.equals("검토중") || status.equals("진단중")){
		statusClass = "waiting";
	}else if(status.equals("수리중") || status.equals("진단완료")){
		statusClass = "renting";
	}

	String symptom = rb.getSymptom().replace("\n", "<br>");

	String diagnosis = rb.getDiagnosis();
	if(diagnosis == null || diagnosis.equals("")){
		diagnosis = "아직 진단 전입니다. 진단이 끝나면 이곳에 결과가 표시됩니다.";
	}else{
		diagnosis = diagnosis.replace("\n", "<br>");
	}

	DecimalFormat df = new DecimalFormat("###,###");
	String costStr = df.format(rb.getRepair_cost());
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 수리 신청서</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function symptomCheck(){
		var f = document.symptomForm;
		if(f.symptom.value == ""){
			alert("고장 증상을 입력하세요");
			f.symptom.focus();
			return false;
		}
		return confirm("고장 증상을 수정하시겠습니까?");
	}
	function checkCancel(repair_num){
		var answer = confirm("수리 신청을 취소하시겠습니까?");
		if(answer){
			location.href = "repairCancelPro.jsp?repair_num=" + repair_num;
		}
	}
	function goPay(repair_num){
		location.href = "<%=request.getContextPath()%>/common/payForm.jsp?type=repair&repair_num=" + repair_num;
	}
</script>
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>

<div class="rental-container">
	<div class="sub-tab">
		<a href="repair_main.jsp">수리 신청</a>
		<a class="on" href="list.jsp">내 수리 내역</a>
	</div>
	<h1>수리 신청서</h1>
	<p class="page-desc">신청하신 수리 내용과 진단 결과를 확인하세요.</p>

	<div class="rental-card view-paper">
		<table class="view-head">
			<tr>
				<td>신청 번호 <b><%=rb.getRepair_num()%></b></td>
				<td>신청일 <b><%=rb.getReg_date()%></b></td>
				<td align="right"><span class="rental-status <%=statusClass%>"><%=status%></span></td>
			</tr>
		</table>

		<h2 class="view-title">신청자 정보</h2>
		<table class="detail-table">
			<tr><th>이름</th><td><%=mb.getName()%></td></tr>
			<tr><th>연락처</th><td><%=mb.getPhone()%></td></tr>
			<tr><th>이메일</th><td><%=mb.getEmail()%></td></tr>
			<tr><th>주소</th><td><%=mb.getAddress()%></td></tr>
		</table>

		<h2 class="view-title">수리 기기</h2>
		<table class="detail-table">
			<tr><th>기기 분류</th><td><%=rb.getRepair_category()%></td></tr>
			<tr><th>모델명</th><td><b><%=rb.getModel_name()%></b></td></tr>
			<tr><th>수리 방법</th><td><%=rb.getRepair_method()%></td></tr>
			<tr><th>고장 증상</th>
				<td>
			<%
				if(status.equals("접수대기")){
			%>
					<form name="symptomForm" method="post" action="repairSymptomUpdatePro.jsp" onsubmit="return symptomCheck()">
						<input type="hidden" name="repair_num" value="<%=rb.getRepair_num()%>">
						<textarea name="symptom" rows="4" maxlength="1000"><%=rb.getSymptom()%></textarea>
						<p class="field-help">접수대기 상태에서만 수정할 수 있습니다.</p>
						<div class="button-row">
							<input type="submit" class="btn-small btn-view" value="고장 증상 수정">
						</div>
					</form>
			<%
				}else{
					out.print(symptom);
				}
			%>
				</td>
			</tr>
		</table>

		<h2 class="view-title">진단 결과</h2>
		<table class="detail-table">
			<tr><th>진단 내용</th><td><%=diagnosis%></td></tr>
		</table>

		<div class="detail-total">
			<span>수리 비용</span>
		<%
			if(rb.getRepair_cost() == 0){
		%>
			<strong>견적 대기</strong>
		<%
			}else{
		%>
			<strong><%=costStr%>원</strong>
		<%
			}
		%>
		</div>
	</div>

	<div class="button-row">
		<input type="button" class="btn-outline" value="목록으로" onclick="location.href='list.jsp'">
	<%
		if("접수대기".equals(status)){
	%>
		<input type="button" class="rental-btn" value="신청 취소" onclick="checkCancel('<%=rb.getRepair_num()%>')">
	<%
		}else if("진단완료".equals(status) && rb.getRepair_cost() > 0){
	%>
		<input type="button" class="rental-btn" value="결제하기" onclick="goPay('<%=rb.getRepair_num()%>')">
	<%
		}else if("결제 완료".equals(status)){
	%>
		<input type="button" class="btn-small" value="결제 완료" disabled>
	<%
		}
	%>
	</div>
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>