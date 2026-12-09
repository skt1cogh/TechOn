<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/form.css">
<%
	request.setCharacterEncoding("UTF-8");

	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null || !mem_id.equals("admin")){
%>
	<script type="text/javascript">
		alert("관리자만 이용할 수 있습니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};
%>
<script type="text/javascript">
	function clickSubmit(){
		var f = document.rentalForm;

		var checked = false;
		for(var i=0; i<f.category_code.length; i++){
			if(f.category_code[i].checked){
				checked = true;
			}
		}
		if(!checked){
			alert("분류를 선택하세요");
			return false;
		}

		if(f.model_name.value == ""){
			alert("모델명을 입력하세요");
			f.model_name.focus();
			return false;
		}

		if(f.day_price.value == ""){
			alert("일일 대여료를 입력하세요");
			f.day_price.focus();
			return false;
		}
		if(isNaN(f.day_price.value)){
			alert("일일 대여료는 숫자로 입력하세요");
			f.day_price.select();
			return false;
		}
		return true;
	}
</script>

<form name="rentalForm" method="post" action="rental_insertPro.jsp" enctype="multipart/form-data">
<table border="1" align="center">
	<caption>대여 상품 등록</caption>

	<tr>
		<td class="req">분류</td>
		<td>
			<div class="opts wide">
			<% for(int i=0; i<category.length; i++){ %>
			<label><input type="radio" name="category_code" value="<%=category[i]%>"><%=categoryName[i]%></label>
			<% } %>
			</div>
		</td>
	</tr>

	<tr>
		<td class="req">모델명</td>
		<td><input type="text" name="model_name" maxlength="100"></td>
	</tr>

	<tr>
		<td class="req">일일 대여료</td>
		<td>
			<input type="text" name="day_price">
			<span class="hint">하루 대여료를 숫자만 입력하세요. (예: 15000)</span>
		</td>
	</tr>
	<tr>
		<td>상품 사진</td>
		<td>
			<input type="file" name="rental_img" accept="image/*">
			<span class="hint">사진을 올리면 rental_상품번호.jpg 로 저장됩니다. (선택)</span>
		</td>
	</tr>

	<tr>
		<td colspan="2" align="center">
			<input type="button" value="목록으로" onclick="location.href='rental_repair.jsp?category=대여'">
			<input type="submit" value="대여 상품 등록" onClick="return clickSubmit()">
		</td>
	</tr>

</table>
</form>
