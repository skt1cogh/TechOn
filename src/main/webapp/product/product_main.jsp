<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=12">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
$(document).ready(function(){
	
	var middle = "";

	$(".cate_btn").click(function(){
		
		middle = $(this).val();


		$.ajax({
			url : "mainFilterPro.jsp",
			data : {middle : $(this).val()},
			success : function(result){
				$("#mainFilterBody").html(result);
				$("#mainFilter").show();
			},

		});
	}); // cate_btn 필터기능


	$("#filterSearch").click(function(){

		var filterList = "";

		$(".value_checkbox:checked").each(function(){
			if(filterList != ""){
				filterList += "|";
			}
			filterList += $(this).attr("name") + ":" +  $(this).val();
		});                                         

		$.ajax({
			url : "filterSearchPro.jsp",
			data : {spec : filterList,
					category : middle},
			success : function(result){
				$("#filterResult").html(result);
				$("#filterResult").show();
			},

		});


	}); // 선택 상품보기(필터기능)  
	
	$("#filterReset").click(function(){
		
		$(".value_checkbox").prop("checked", false);
		
		$("#filterResult").empty();
		
	}); // 필터 초기화
	
	$("select[name=sort]").on("change", function(){
		
		$.ajax({
			url : "sortPro.jsp",
			data : {sort : $(this).val()},
			success : function(result){
				$("#allProduct").html(result);
			},

		});
		
	}); // 정렬
	
	$("input[name=keyword]").on("keyup", function(){
		
		var state = $(this).val();
		
		if(state == ""){
			$("#searchResult").empty().hide();
			return;
		}
		
		$.ajax({
			url : "searchKeyUp.jsp",
			data : {search : $(this).val()},
			success : function(result){
				$("#searchResult").html(result).show();
			},

		});
		
		
	}); // 검색창

}); // document ready
</script>

    <%@ include file="/common/header.jsp" %>
    
  	<div class="em-page">                        

	<div class="em-search">     
	 	<div class="em-search-box">             
		<form action="searchProduct.jsp" method="get">    
			<input type="search" name="keyword" placeholder="찾는 제품이나 모델명을 입력하세요">
			<button type="submit" value="검색">검색</button>    
		</form>
		<div id="searchResult" class="search-result"></div> 
	</div>
	</div>
	
	 
	
	
	<section class="cat-box">

	<ul class="cat-list">

		<!-- 대분류 1개 = li 1개 (필요한 만큼 복사) -->
		<li>
			<a href="#">PC부품</a>          <!-- 왼쪽 검정 칸에 보이는 글자 -->
			<div class="cat-sub">               <!-- 마우스 올리면 오른쪽에 펼쳐지는 판 -->
					<h3>PC부품<small>10개 분류</small></h3>      <!-- 제목 + 회색 작은 글씨 -->

			<div class="em-sub-grid">                    <!-- 버튼 격자 -->
				<button value="cpu" class="cate_btn">CPU</button>
				<button value="mainboard" class="cate_btn">메인보드</button>
				<button value="ram" class="cate_btn">메모리</button>
				<button value="ssd" class="cate_btn">SSD</button>
				<button value="hdd" class="cate_btn">HDD</button>
				<button value="vga" class="cate_btn">그래픽카드</button>
				<button value="power" class="cate_btn">파워</button>
				<button value="monitor" class="cate_btn">모니터</button>
				<button value="keyboard" class="cate_btn">키보드</button> 
				<button value="mouse" class="cate_btn">마우스</button>
				
			</div>
			
			</div>
		</li>

		<li>
			<a href="#">가전제품</a>
			<div class="cat-sub">
				<h3>가전제품<small>10개 분류</small></h3>
				
				<div class="em-sub-grid">                    <!-- 버튼 격자 -->
				<button value="washer" class="cate_btn">세탁기</button>
				<button value="vacuum" class="cate_btn">청소기</button>
				<button value="fridge" class="cate_btn">냉장고</button>
				<button value="microwave" class="cate_btn">전자레인지</button>
				<button value="tv" class="cate_btn">TV</button>
				<button value="ricecooker" class="cate_btn">밥솥</button>
				
				
			</div>
			</div>
		</li>
		
		<li>
			<a href="#">모바일</a>
			<div class="cat-sub">
				<!-- 여기 채우기 -->
			</div>
		</li>

	</ul>
	


	<!-- 아무 메뉴에도 마우스를 안 올렸을 때 보이는 칸 -->
	<div class="cat-guide">
		<!-- 여기 채우기: 안내 문구 -->
	</div>

</section>



<div id="mainFilter" class="em-card em-filter">
	<div id="mainFilterBody"></div>
	<div style="text-align:right; margin-top:14px">
		<button type="button" class="em-btn" id="filterSearch">필터 검색</button>
		<button type="button" class="em-btn ghost" id="filterReset">초기화</button>
	</div>
</div>




<div id="filterResult"></div>

<%@ include file="newsBox.jsp" %>
	
</div>
	<!-- 나머지 내용 -->
<aside class="em-card em-cart">
			<h2 class="em-title">장바구니 <span id="cartCount">0</span></h2>

			<div class="em-cart-empty" id="cartEmpty">담은 상품이 없어요</div>
			<ul class="em-cart-list" id="cartList"></ul>

			<div class="em-cart-total"><span>합계</span><b id="cartTotal">0원</b></div>

			<a href="<%=request.getContextPath()%>/estimate/cartList.jsp" class="em-cart-btn">견적서 만들기</a>
			<a href="<%=request.getContextPath()%>/estimate/cartList.jsp" class="em-cart-btn ghost">장바구니 보기</a>
</aside>
    
    <div style="min-height: 600px;"> 
   
   	<%
   	
   	ProductDao pdao = ProductDao.getInstance(); 
   	
   	ArrayList<ProductBean> list = pdao.selectAllProduct();
   	
   	String requestFd = request.getContextPath();
   	
   	DecimalFormat df = new DecimalFormat("###,###");
   	
   	
   	%>
   	
   	
   	
   	<table class="prod-tbl">
   		<caption>
			전체 상품
			<select name="sort" class="prod-sort">
				<option value="">정렬</option>
				<option value="new">최신등록순</option>
				<option value="expensive">가격높은순</option>
				<option value="cheap">가격낮은순</option>
			</select>
		</caption>
		<thead>
   		<tr>
   			<td>상품번호</td>
   			<td>카테고리코드</td>
   			<td>상품명</td>
   			<td>제조사</td>
   			<td>가격</td>
   			<td>재고수량</td>
   			<td>세부스펙</td>
   			<td>이미지</td>
   			<td>구매</td>
   		</tr>
   		</thead>
   		<tbody id="allProduct">
   		<%for(int i=0; i<list.size(); i++){%>
   			<tr>
   			<td><%=list.get(i).getProd_num() %></td>	
   			<td><%=list.get(i).getCategory_code() %></td>	
   			<td><%=list.get(i).getProd_name() %></td>	
   			<td><%=list.get(i).getCompany() %></td>	
   			<td><%=df.format(list.get(i).getPrice())%></td>	
   			<td><%=list.get(i).getStock() %></td>	
   			<td><%=list.get(i).getSpec_detail() %></td>
   			<td><img src="<%=requestFd%>/images/<%=list.get(i).getProd_img()%>" width="200" height="200"></td>
   			<td>
			<div class="prod-actions">
				<form method="post" action="cartAddMain.jsp">
					<input type="hidden" name="prod_num" value="<%=list.get(i).getProd_num()%>">
					<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
				</form>
				<form method="post" action="#">
					<input type="hidden" name="prod_num" value="<%=list.get(i).getProd_num()%>">
					<button type="submit" class="btn-buy">구매</button>
				</form>
			</div>
			</td> 
   			</tr>
   		<%}%>
   		</tbody>
   			
   		
   	</table>
   	
    
    </div>
    
    <%@ include file="/common/footer.jsp" %>