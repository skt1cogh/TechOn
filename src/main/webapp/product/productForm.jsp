   <%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="product.SpecConfig" %>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/form.css">
<%
	request.setCharacterEncoding("UTF-8");
	String[] top = SpecConfig.getTop();
  String[] m = SpecConfig.getMiddle("PC부품");    // {"cpu", "mainboard", ...}
  String[] app = SpecConfig.getMiddle("가전제품"); // {"청소기", "냉장고"}
  String[] mobile = SpecConfig.getMiddle("모바일"); // {"청소기", "냉장고"}
  String pageNum = request.getParameter("pageNum"); //페이지 번호
%>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
	$(document).ready(function(){
		
		var spec_detail  = "";
		
		$("#spec").hide();
		$("#detail").hide();
		
		$("input[name=top]").on("change", function(){
			$("#middle").html("");  
			$("#spec").html("");
			$("#detail").html("");  
			
			
			$.ajax({
				url : "productFormSpec.jsp",
				data : {top : $(this).val()},
				success : function(result){
					$("#middle").html(result);
					$("#middle").show();
				},
				
			});
			
		}); // top
		$(document).on("change", "input[name=middle]", function(){
			$("#spec").html("");
			$("#detail").html("");  
			
			
			$.ajax({
				url : "productFormSpec.jsp",
				data : {middle : $(this).val()},
				success : function(result){
					$("#spec").html(result);
					$("#spec").show();
				},
				
			});
			
		}); //  middle
		
		$(document).on("change", "input[name=spec]", function(){
			
			$("#detail").html("");  
			
			$.ajax({
				url : "productFormSpec.jsp",
				data : {middle : $("input[name=middle]:checked").val(),
					value : $(this).val()},
				success : function(data){
					$("#detail").html(data);
					$("#detail").show();
				},
				
			});
		}); // value
		
		$("#spec_btn").click(function(){
			
			var sp = $("input[name=spec]:checked").val();     
			var dt = $("input[name=value]:checked").val();    
			
			
			if(dt == "기타"){                                   // 기타면 입력한 값으로 바꿈
				dt = $.trim($("#etc_input").val());
				if(dt == ""){ 
					alert("직접 입력칸을 채워주세요"); $("#etc_input").focus(); 
					return; }
				
			}
			
			if(spec_detail !=""){
				spec_detail  += "|";
			}
			spec_detail += sp + ":" + dt;
			
			$("#spec_detail").val(spec_detail);
			showSpec();
			
			
			
			$("#etcRow").hide();                                // 넣고 나면 입력칸 정리
			$("#etc_input").val("");
			
		}); // 스펙저장 버튼 눌렀을때 누적
		
		$(document).on("change", "input[name=value]", function(){
			if($(this).val() == "기타"){
				$("#etcRow").show();
				$("#etc_input").val("").focus();
			} else {
				$("#etcRow").hide();
				$("#etc_input").val("");
			}
		}); // 스펙세부에서 기타 버튼을 눌렀을 때
		
		function showSpec(){
			var box = $("#spec_show").empty();
			
			var arr = spec_detail.split("|");                 // ["소켓:TR4", "코어:10코어"]
			for(var i=0; i<arr.length; i++){
				box.append($("<span>").text(arr[i]));         // 하나씩 칩 모양으로
			}
		} // 넣은 스펙 보여주는 부분
		
		
		$(document).on("click", "#spec_show span", function(){
			var item = $(this).text();                                  
			spec_detail = spec_detail.split("|").filter(function(s){ return s != item; }).join("|");
			$("#spec_detail").val(spec_detail);
			showSpec();
		}); // 누른 스펙 지우기
		
		

		
	});
	
	function clickSubmit(){
		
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
		
		if(!$("input[name=middle]:checked").val()){
			alert("중분류는 꼭 선택하세요");
			return false;
		}
		
		

		
		
		

			
	}; // 유효성 검사
	

	
</script>

<form name="productForm" method="post" action="productPro.jsp" enctype="multipart/form-data">
<table border="1" align="center">
	<caption>상품등록</caption>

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
		<input type="hidden" name="pageNum" value="<%=pageNum%>"></td> 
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
		<td>스펙 대분류</td>
		
		<td id="top">
			<div class="opts wide">
			<% for(int i=0; i<top.length; i++){ %>
			<label><input type="radio" name="top" value="<%=top[i]%>"><%=top[i]%></label>
			<% } %>
		</div>
		</td>
	</tr>
	<tr>
		<td>스펙 중분류</td>
		
		<td id="middle">
		
		</td>
	</tr>
	<tr>
		<td>스펙 소분류</td>
		<td id="spec"></td>
	</tr>
	<tr>
		<td>스펙 세부</td>
		<td id="detail"></td>
	</tr>
	<tr id="etcRow" style="display:none">
	<td>직접 입력</td>
	<td><input type="text" id="etc_input" maxlength="40"></td>
	</tr>
	<tr>
		<td colspan="2" align="center"><input type="button" value="스펙누적저장" id="spec_btn">
		<input type="hidden" name="spec_detail" id="spec_detail">
		</td>      
	</tr>
	<tr>
		<td colspan="2">
			누적 스펙 <br>
			<div id="spec_show" class="spec-view"></div>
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