<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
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

	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.selectMemberByNum(mem_num);

	String[] category = {"PC", "가전제품", "모바일"};
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 수리 신청</title>
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function repairCheck() {
		var f = document.repairForm;
		if (f.repair_category.value == "") {
			alert("기기 분류를 선택하세요.");
			f.repair_category.focus();
			return false;
		}
		if (f.model_name.value == "") {
			alert("모델명을 입력하세요.");
			f.model_name.focus();
			return false;
		}
		if (f.symptom.value == "") {
			alert("고장 증상을 입력하세요.");
			f.symptom.focus();
			return false;
		}
		return confirm("수리를 신청하시겠습니까?");
	}
</script>
</head>
<body class="rental-page">
	<%@ include file="/common/header.jsp"%>

	<div class="rental-container">
		<div class="sub-tab">
			<a class="on" href="repair_main.jsp">수리 신청</a>
			<a href="list.jsp">내 수리 내역</a>
		</div>
		<h1>수리 신청</h1>
		<p class="page-desc">고장 난 기기와 증상을 알려 주세요. 진단 후 수리 비용을 안내해 드립니다.</p>

		<form name="repairForm" method="post" action="repairPro.jsp"
			onsubmit="return repairCheck()">
			<div class="rental-card">
				<h2>신청자 정보</h2>
				<p class="section-desc">회원정보를 기준으로 신청됩니다.</p>
				<table class="form-table applicant-table">
					<tr>
						<th>이름</th>
						<td><input type="text" value="<%=mb.getName()%>" readonly></td>
						<th>연락처</th>
						<td><input type="text" value="<%=mb.getPhone()%>" readonly></td>
					</tr>
					<tr>
						<th>이메일</th>
						<td colspan="3"><input type="text" value="<%=mb.getEmail()%>" readonly></td>
					</tr>
					<tr>
						<th>주소</th>
						<td colspan="3"><input type="text" value="<%=mb.getAddress()%>" readonly></td>
					</tr>
				</table>
			</div>

			<div class="rental-card">
				<h2>수리 정보</h2>

				<label class="field-label">기기 분류</label>
				<select name="repair_category">
					<option value="">기기 분류를 선택하세요</option>
				<%
					for(int i=0; i<category.length; i++){
				%>
					<option value="<%=category[i]%>"><%=category[i]%></option>
				<%
					}
				%>
				</select>

				<label class="field-label">모델명</label>
				<input type="text" name="model_name" maxlength="30" placeholder="예) LG 그램 16, 삼성 비스포크 냉장고">

				<label class="field-label">고장 증상</label>
				<textarea name="symptom" rows="6" maxlength="300"
					placeholder="언제부터, 어떤 증상이 있는지 자세히 적어 주세요."></textarea>

				<label class="field-label">수리 방법</label>
				<div class="method-row">
					<label class="choice"><input type="radio" name="repair_method" value="방문" checked> 방문 (매장에 직접 맡기기)</label>
					<label class="choice"><input type="radio" name="repair_method" value="출장"> 출장 (기사님 방문)</label>
					<label class="choice"><input type="radio" name="repair_method" value="택배"> 택배 (택배로 보내기)</label>
				</div>

				<p class="field-help">수리 비용은 기기를 진단한 뒤 관리자가 안내해 드립니다.</p>

				<div class="button-row">	
					<input type="submit" class=	"rental-btn" value="수리 신청하기">
				</div>
			</div>
		</form>
	</div>

	<%@ include file="/common/footer.jsp"%>
</body>
</html>
