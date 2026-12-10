<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.ArrayList"%>
<%@page import="member.MemberBean"%>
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
	MemberBean mb = rdao.getMember(mem_num);
	ArrayList<RentalBean> plists = rdao.productAll();

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};

	int selNum = 0;
	if(request.getParameter("rental_prod_num") != null){
		selNum = Integer.parseInt(request.getParameter("rental_prod_num"));
	}

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	Date now = new Date();
	String today = sdf.format(now);
	String tomorrow = sdf.format(new Date(now.getTime() + 1000 * 60 * 60 * 24));
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 신청</title>
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	var f_sel = new Array();
	var s_selText = new Array();
	var s_selNum = new Array();
	var s_selPrice = new Array(); 
	var s_selImage = new Array(); 
	var s_selDetail = new Array();
<%
	for(int i=0; i<category.length; i++){
%>
	f_sel[<%=i%>] = '<%=categoryName[i]%>';
	s_selText[<%=i%>] = new Array();
	s_selNum[<%=i%>] = new Array();
	s_selPrice[<%=i%>] = new Array();
	s_selImage[<%=i%>] = new Array();
	s_selDetail[<%=i%>] = new Array();
<%
		int k = 0;
		for(RentalBean pb : plists){
			if(category[i].equals(pb.getCategory_code())){
				String image = "";
				if(pb.getRental_img() != null){
					image = pb.getRental_img();
				}
				String model = pb.getModel_name().replace("'", "\\'");
				String detail = "";
				if(pb.getRental_detail() != null){
					detail = pb.getRental_detail();
					detail = detail.replace("'", "\\'");
					detail = detail.replace("\r\n", "<br>");
					detail = detail.replace("\n", "<br>");
				}
%>
	s_selText[<%=i%>][<%=k%>] = '<%=model%>';
	s_selNum[<%=i%>][<%=k%>] = <%=pb.getRental_prod_num()%>;
	s_selPrice[<%=i%>][<%=k%>] = <%=pb.getDay_price()%>;
	s_selImage[<%=i%>][<%=k%>] = '<%=image%>';
	s_selDetail[<%=i%>][<%=k%>] = '<%=detail%>';
<%
				k++;
			}
		}
	}
%>

	function init(fm){
		fm.category.options[0] = new Option("제품 분류를 선택하세요", "");
		fm.rental_prod_num.options[0] = new Option("제품 모델을 선택하세요", "");

		for(i=0; i<f_sel.length; i++){
			fm.category.options[i+1] = new Option(f_sel[i]);
		}

		var selNum = <%=selNum%>;
		if(selNum != 0){
			for(var c=0; c<s_selNum.length; c++){
				for(var k=0; k<s_selNum[c].length; k++){
					if(s_selNum[c][k] == selNum){
						fm.category.selectedIndex = c+1;
						firstChange(fm);
						fm.rental_prod_num.selectedIndex = k+1;
						secondChange(fm);
					}
				}
			}
		}
	}

	function firstChange(fm){
		fIndex = fm.category.selectedIndex;

		for(i=fm.rental_prod_num.length-1; i>0; i--){
			fm.rental_prod_num.options[i] = null;
		}
		result.innerHTML = "<div class='product-empty'>제품을 선택하면 사진과 요금이 표시됩니다.</div>";

		if(fIndex == 0){
			return;
		}
		for(i=0; i<s_selText[fIndex-1].length; i++){
			fm.rental_prod_num.options[i+1] = new Option(s_selText[fIndex-1][i], s_selNum[fIndex-1][i]);
		}
	}

	function secondChange(fm){
		fIndex = fm.category.selectedIndex;
		sIndex = fm.rental_prod_num.selectedIndex;

		area = result;
		if(sIndex == 0){
			area.innerHTML = "<div class='product-empty'>제품을 선택하면 사진과 요금이 표시됩니다.</div>";
			return;
		}

		str = "";
		if(s_selImage[fIndex-1][sIndex-1] != ""){
			str += "<div class='product-image-box'>";
			str += "<img src='<%=request.getContextPath()%>/images/";
			str += s_selImage[fIndex - 1][sIndex - 1] + "'>";
			str += "</div>";
		} else {
			str += "<div class='product-image-box'>제품 사진이 없습니다.</div>";
		}
		str += "<h3>" + s_selText[fIndex - 1][sIndex - 1] + "</h3>";
		str += "<div class='rate-guide'>일일 대여료 "
				+ s_selPrice[fIndex - 1][sIndex - 1] + "원</div>";
		if(s_selDetail[fIndex - 1][sIndex - 1] != ""){
			str += "<div class='field-help'>" + s_selDetail[fIndex - 1][sIndex - 1] + "</div>";
		}
		area.innerHTML = str;
	}

	function rentalCheck() {
		var f = document.rentalForm;
		if (f.rental_prod_num.value == "") {
			alert("대여할 제품을 선택하세요.");
			return false;
		}
		if (f.start_date.value.length != 10 || f.end_date.value.length != 10) {
			alert("시작일과 종료일을 선택하세요.");
			f.start_date.focus();
			return false;
		}
		if (f.start_date.value < "<%=today%>") {
			alert("시작일은 오늘 이후로 선택하세요.");
			f.start_date.focus();
			return false;
		}
		if (f.start_date.value > f.end_date.value) {
			alert("종료일은 시작일보다 빠를 수 없습니다.");
			f.end_date.focus();
			return false;
		}
		return confirm("대여를 신청하시겠습니까?");
	}
</script>
</head>
<body class="rental-page" onLoad="init(document.rentalForm)">
	<%@ include file="/common/header.jsp"%>

	<div class="rental-container">
		<div class="sub-tab">
			<a href="rentalProduct.jsp">대여 상품</a>
			<a class="on" href="rental_main.jsp">대여 신청</a> <a href="list.jsp">내
				대여 내역</a>
		</div>
		<h1>대여 신청</h1>
		<p class="page-desc">필요한 제품과 대여 기간을 선택해 주세요.</p>

		<form name="rentalForm" method="post" action="rentalPro.jsp"
			onsubmit="return rentalCheck()">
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
						<td colspan="3"><input type="text" value="<%=mb.getEmail()%>"
							readonly></td>
					</tr>
					<tr>
						<th>주소</th>
						<td colspan="3"><input type="text"
							value="<%=mb.getAddress()%>" readonly></td>
					</tr>
				</table>
			</div>

			<div class="rental-card rental-choice-card">
				<h2>대여 정보</h2>
				<table class="product-layout">
					<tr>
						<td class="selection-column"><label class="field-label">제품
								분류</label> <select name="category" onChange="firstChange(this.form)"></select>

							<label class="field-label">제품 모델</label> <select
							name="rental_prod_num" onChange="secondChange(this.form)"></select>

							<label class="field-label">시작일</label> <input type="date"
							name="start_date" value="<%=today%>" min="<%=today%>">

							<label class="field-label">종료일</label> <input type="date"
							name="end_date" value="<%=tomorrow%>" min="<%=today%>">

							<p class="field-help">시작일과 종료일을 모두 포함해 계산합니다.</p> <%
 if (plists.size() == 0) {
 %>
							<p class="field-help">등록된 대여 제품이 없습니다.</p> <%
 }
 %></td>

						<td class="preview-column">
							<div class="product-summary">
								<div id="result">
									<div class="product-empty">제품을 선택하면 사진과 요금이 표시됩니다.</div>
								</div>
								<p class="field-help">총 대여 비용은 일일 대여료 x 대여 일수로 신청할 때 계산됩니다.</p>
							</div>
						</td>
					</tr>
				</table>

				<label class="field-label method-title">대여 방법</label>
				<div class="method-row">
					<label class="choice"><input type="radio"
						name="rental_method" value="방문" checked> 방문</label> <label
						class="choice"><input type="radio" name="rental_method"
						value="출장"> 출장</label> <label class="choice"><input
						type="radio" name="rental_method" value="배송"> 배송</label>
				</div>

				<label class="field-label">요청사항</label>
				<textarea name="rental_note" rows="4" maxlength="160"
					placeholder="필요한 요청사항을 적어 주세요. (선택)"></textarea>

				<div class="button-row">
					<input type="submit" class="rental-btn" value="대여 신청하기">
				</div>
			</div>
		</form>
	</div>

	<%@ include file="/common/footer.jsp"%>
</body>
</html>
