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

	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || pageNum.equals("")){
		pageNum = "1";
	}

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE", "ETC"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품", "기타"};
%>
<script type="text/javascript">
	function clickSubmit(){
		var f = document.rentalForm;

		if(f.category_code.value == ""){
			alert("분류를 선택하세요");
			f.category_code.focus();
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
<input type="hidden" name="pageNum" value="<%=pageNum%>">
<table border="1" align="center">
	<caption>대여 상품 등록</caption>

	<tr>
		<td class="req">분류</td>
		<td>
			<select name="category_code">
				<option value="">분류를 선택하세요</option>
			<%
				for(int i=0; i<category.length; i++){
			%>
				<option value="<%=category[i]%>"><%=categoryName[i]%></option>
			<%
				}
			%>
			</select>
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
		<td>상세 스펙</td>
		<td>
			<textarea name="rental_detail" rows="5" cols="50" maxlength="1000"></textarea>
			<span class="hint">CPU, 메모리, 화면 크기 등 상품 스펙을 적어 주세요. (선택)</span>
		</td>
	</tr>

	<tr>
		<td>상품 사진</td>
		<td>
			<input type="file" name="rental_img" accept="image/*">
			<span class="hint">상품 사진을 올려 주세요. (선택)</span>
		</td>
	</tr>

	<tr>
		<td colspan="2" align="center">
			<input type="button" value="목록으로" onclick="location.href='rental_repair.jsp?category=대여&pageNum=<%=pageNum%>'">
			<input type="submit" value="대여 상품 등록" onClick="return clickSubmit()">
		</td>
	</tr>

</table>
</form>
