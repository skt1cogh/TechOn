<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/form.css">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
	$(document).ready(function(){
		
		
		
		
		
	});
	
	function clickSubmit(){
		
		var spec_detail = "";

		$(".specPlus").each(function () {
			if ($(this).val() == ""){
				return;                 
			}
			if (spec_detail != ""){
				spec_detail += "|";       
			}
			spec_detail += $(this).attr("data-label") + ":" + $(this).val();
		});
		
		$("input[name=spec_detail]").val(spec_detail);
		
		
		//  유효성 검사
		
		if($("select[name=prod_stat]").val() == ""){
			alert("상품상태를 선택하세요");
			$("select[name=prod_stat]").focus();
			return false;
		}
		
		if($.trim($("input[name=prod_date]").val()) == ""){
			alert("상품등록일을 입력하세요");
			$("input[name=prod_date]").focus();
			return false;
		}
		
		
		if($.trim($("input[name=prod_name]").val()) == ""){
			alert("제품/모델명을 입력하세요");
			$("input[name=prod_name]").focus();
			return false;
		}

		if($.trim($("input[name=company]").val()) == ""){
			alert("제조사를 입력하세요");
			$("input[name=company]").focus();
			return false;
		}
		
		if($.trim($("input[name=price]").val()) == ""){
			alert("가격을 입력하세요");
			$("input[name=price]").focus();
			return false;
		}
		if(isNaN($.trim($("input[name=price]").val()))){
			alert("가격은 숫자로 입력하세요");
			$("input[name=price]").select();
			return false;
		}
		
		if($.trim($("input[name=stock]").val()) == ""){
			alert("재고수량을 입력하세요");
			$("input[name=stock]").focus();
			return false;
		}
		if(isNaN($.trim($("input[name=stock]").val()))){
			alert("재고수량은 숫자로 입력하세요");
			$("input[name=stock]").select();
			return false;
		}
		
		
		
	}

</script>

    
<%
	String pageNum = request.getParameter("pageNum"); //페이지 번호
	ProductDao pdao = ProductDao.getInstance();
	
	
		
	
	
%>

<form name="pcForm" method="post" action="productPro.jsp" enctype="multipart/form-data">
	<input type="hidden" name = "spec_detail">
	<input type="hidden" name ="middle" value="pc"> 
<table border="1" align="center">

	<caption>PC상품등록</caption>

	<tr>
		<td>상품상태</td>
		<td>
			<select name="prod_stat">
				<option value="">선택하세요</option>
				<option value="입고대기">입고대기</option>
				<option value="판매중">판매중</option>
				<option value="품절">품절</option>
			</select>
		</td>
	</tr>
	<tr>
		<td>상품등록일</td>
		<td><input type="date" name="prod_date"> 
		 
	</tr>
	
	<tr>
		<td>제품명/모델명</td>
		<td><input type="text" name="prod_name"></td>
	</tr>
	
	<tr>
		<td>제조사</td>
		<td><input type="text" name="company"></td>
	</tr>
	
	<tr>
		<td>판매가격</td>
		<td><input type="text" name="price"></td>
	</tr>
	
	
	<tr>
		<td>재고수량</td>
		<td><input type="text" name="stock"></td>
	</tr>
	
	<tr>
		<td>CPU</td>
		<td>
		<select name="CPU" class="specPlus" data-label="CPU">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistCpu = pdao.selectByCategory("cpu");
			for(int i=0; i<plistCpu.size(); i++){%>
				<option value="<%=plistCpu.get(i).getProd_name()%>"><%=plistCpu.get(i).getProd_name()%></option>
			<%} %>
			
		</select>
		</td>
	</tr>
	<tr>
		<td>MAINBOARD</td>
		<td>
		<select name="MAINBOARD" class="specPlus" data-label="메인보드">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistMain = pdao.selectByCategory("mainboard");
			for(int i=0; i<plistMain.size(); i++){%>
				<option value="<%=plistMain.get(i).getProd_name()%>"><%=plistMain.get(i).getProd_name()%></option>
			<%} %>
		</select>
		</td>
	</tr>
	<tr>
		<td>RAM</td>
		<td>
		<select name="RAM" class="specPlus" data-label="메모리">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistRam = pdao.selectByCategory("ram");
			for(int i=0; i<plistRam.size(); i++){%>
				<option value="<%=plistRam.get(i).getProd_name()%>"><%=plistRam.get(i).getProd_name()%></option>
			<%} %>
			
		</select>
		</td>
	</tr>
	<tr>
		<td>GPU</td>
		<td>
		<select name="GPU" class="specPlus" data-label="그래픽카드">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistGpu = pdao.selectByCategory("gpu");
			for(int i=0; i<plistGpu.size(); i++){%>
				<option value="<%=plistGpu.get(i).getProd_name()%>"><%=plistGpu.get(i).getProd_name()%></option>
			<%} %>
		</select>
		</td>
	</tr>
	<tr>
		<td>SSD</td>
		<td>
		<select name="SSD" class="specPlus" data-label="SSD">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistSsd = pdao.selectByCategory("ssd");
			for(int i=0; i<plistSsd.size(); i++){%>
				<option value="<%=plistSsd.get(i).getProd_name()%>"><%=plistSsd.get(i).getProd_name()%></option>
			<%} %>
			
		</select>
		</td>
	</tr>
	<tr>
		<td>HDD</td>
		<td>
		<select name="HDD" class="specPlus" data-label="HDD">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistHdd = pdao.selectByCategory("hdd");
			for(int i=0; i<plistHdd.size(); i++){%>
				<option value="<%=plistHdd.get(i).getProd_name()%>"><%=plistHdd.get(i).getProd_name()%></option>
			<%} %>
			
		</select>
		</td>
	</tr>
	<tr>
		<td>POWER</td>
		<td>
		<select name="POWER" class="specPlus" data-label="파워">
			<option value="">선택</option>
			<%
			ArrayList<ProductBean> plistPower = pdao.selectByCategory("power");
			for(int i=0; i<plistPower.size(); i++){%>
				<option value="<%=plistPower.get(i).getProd_name()%>"><%=plistPower.get(i).getProd_name()%></option>
			<%} %>
			
		</select>
		</td>
	</tr>
	

	
	<tr>
		<td>상품 이미지</td>
		<td><input type="file" name="prod_img"></td>
	</tr>
	<tr>
		<td colspan="2" align="center">
		<input type="submit" value="상품등록" onClick="return clickSubmit()">
		<input type="button" value="등록취소" onClick="javascript:history.back()">  
		</td>      
	    
	</tr>
	

</table>
</form>

