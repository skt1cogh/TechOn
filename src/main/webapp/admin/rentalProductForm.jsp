<%@page import="java.io.File"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null){
		// 로그인 후 이 페이지로 돌아오도록 주소를 세션에 저장
		String returnUrl = "/admin/rentalProductForm.jsp";
		if(request.getParameter("rental_prod_num") != null){
			returnUrl += "?rental_prod_num=" + request.getParameter("rental_prod_num");
		}
		session.setAttribute("returnUrl", returnUrl);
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

	String num = request.getParameter("rental_prod_num");
	RentalBean pb = null;
	if(num != null){
		pb = rdao.selectByProdNum(Integer.parseInt(num));
	}
	if(pb == null){
		pb = new RentalBean();
		pb.setModel_name("");
		pb.setCategory_code("NOTEBOOK");
	}
	boolean isNew = (pb.getRental_prod_num() == 0);

	String title = "대여 상품 정보 수정";
	if(isNew){
		title = "새 대여 상품 등록";
	}

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};

	File imgFile = new File(config.getServletContext().getRealPath("/images/rental"), "rental_" + pb.getRental_prod_num() + ".jpg");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - <%=title%></title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function productCheck(){
		var f = document.productForm;
		if(f.model_name.value == ""){
			alert("모델명을 입력하세요.");
			f.model_name.focus();
			return false;
		}
		if(f.day_price.value == "" || isNaN(f.day_price.value) || f.day_price.value < 1){
			alert("일일 요금을 숫자로 입력하세요.");
			f.day_price.focus();
			return false;
		}
		return confirm("상품 정보를 저장하시겠습니까?");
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
			<a href="rentalList.jsp">대여 신청 관리</a>
			<a class="on" href="rentalProductList.jsp">대여 상품 · 요금 관리</a>
		</div>

		<div class="rental-card product-form">
			<h2><%=title%></h2>

			<form name="productForm" method="post" action="rentalProductPro.jsp"
				enctype="multipart/form-data" onsubmit="return productCheck()">
				<input type="hidden" name="rental_prod_num" value="<%=pb.getRental_prod_num()%>">

				<label>제품 분류</label>
				<select name="category_code">
				<%
					for(int i=0; i<category.length; i++){
				%>
					<option value="<%=category[i]%>" <%if(category[i].equals(pb.getCategory_code())){%> selected <%}%>><%=categoryName[i]%></option>
				<%
					}//for
				%>
				</select>

				<label>제품 모델명</label>
				<input type="text" name="model_name" maxlength="100" value="<%=pb.getModel_name()%>">

				<label>제품 사진</label>
				<div class="photo-area">
				<%
					if(!isNew && imgFile.exists()){
				%>
					<img src="<%=request.getContextPath()%>/images/rental/rental_<%=pb.getRental_prod_num()%>.jpg" style="display:block;">
				<%
					}else{
				%>
					<p>등록된 사진이 없습니다.</p>
				<%
					}
				%>
				</div>
				<input type="file" name="rental_img" accept="image/*">
				<p class="photo-name">사진을 선택하지 않으면 기존 사진이 그대로 유지됩니다.</p>

				<label>일일 요금 (원)</label>
				<input type="text" name="day_price" maxlength="10" value="<%if(!isNew){%><%=pb.getDay_price()%><%}%>">

				<div class="button-row">
					<input type="button" class="btn-outline" value="목록으로" onclick="location.href='rentalProductList.jsp'">
					<input type="submit" class="rental-btn" value="상품 정보 저장">
				</div>
			</form>
		</div>
	</div>

	<%@ include file="/common/footer.jsp" %>
</body>
</html>