<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=22">
<style type="text/css">
	/* 상품 표 안의 링크만 (헤더 메뉴에는 적용 안 되게) */
	.prod-tbl a, .prod-tbl a:visited {
	    color: inherit;
	    text-decoration: none;
	}
</style>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script type="text/javascript">
$(document).ready(function(){
	
	
	
	var middle = "";
	var middleName = "";

	$(".cate_btn").click(function(){
		
		middle = $(this).val();
		middleName = $(this).text();


		$.ajax({
			url : "mainFilterPro.jsp",
			data : {middle : $(this).val(),
				middleName : $(this).text()},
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
	
		<li>
			<a href="searchProduct.jsp?pc=pc">PC본체</a>          <!-- 왼쪽 검정 칸에 보이는 글자 -->
			
		</li>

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
				<button value="gpu" class="cate_btn">그래픽카드</button>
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
				<h3>가전제품<small>10개 분류</small></h3>
				
				<div class="em-sub-grid">                    <!-- 버튼 격자 -->

				<button value="phone" class="cate_btn">휴대폰</button>
				<button value="tablet" class="cate_btn">태블릿</button>
				<button value="smartwatch" class="cate_btn">스마트워치</button>
				<button value="laptop" class="cate_btn">노트북</button>
				<button value="earbuds" class="cate_btn">이어버드</button>
				
				
			</div>
			</div>
		</li>

	</ul>
	

 <!-- 이미지 슬라이드 (부트스트랩 캐러셀) -->
	<div class="cat-guide cat-guide-banner">
  <div id="mainBanner" class="carousel slide" data-bs-ride="carousel" data-bs-interval="5000" data-bs-pause="true">
    <div class="carousel-inner">
      <div class="carousel-item active">
        <img src="<%=request.getContextPath()%>/images/banner2.png" class="d-block w-100" alt="메인 배너 1">
      </div>
      <div class="carousel-item">
        <img src="<%=request.getContextPath()%>/images/banner3.png" class="d-block w-100" alt="메인 배너 2">
      </div>
      <div class="carousel-item">
        <img src="<%=request.getContextPath()%>/images/banner4.png" class="d-block w-100" alt="메인 배너 3">
      </div>
      <div class="carousel-item">
        <img src="<%=request.getContextPath()%>/images/banner5.png" class="d-block w-100" alt="메인 배너 4">
      </div>
      <div class="carousel-item">
        <img src="<%=request.getContextPath()%>/images/banner6.png" class="d-block w-100" alt="메인 배너 4">
      </div>
    </div>
  </div>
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

<%-- ===== 추천 PC본체 ===== --%>
<%
	ProductDao pdao = ProductDao.getInstance(); 
	DecimalFormat df = new DecimalFormat("###,###");
	ArrayList<ProductBean> pclist = pdao.selectByCategory("pc");
	
%>
<section class="pc-pick">
	<div class="pc-pick-head">
		<h2><i class="bi bi-pc-display"></i> 추천 PC본체</h2>
		<a href="searchProduct.jsp?pc=pc" class="pc-pick-more">PC본체 전체 보기 <i class="bi bi-chevron-right"></i></a>
	</div>

	<div class="pc-pick-grid">
	<%
   		if(pclist.size() == 0){
   			out.println("등록된 상품이 없습니다.");
   		}else{
   		for(int i=0; i<pclist.size(); i++){%>
   		<%
   			// [파트 3] 숨김 상품은 목록에 안 보이게
   			String prodStat = pclist.get(i).getProd_stat();
   			if(prodStat == null){
   				prodStat = "판매중";
   			}
   			if(prodStat.equals("숨김")){
   				continue;
   			}
   		%>
		<a href="productDetail.jsp?prod_num=<%=pclist.get(i).getProd_num()%>" class="pc-card">
			<div class="pc-card-img">
				<img src="<%=request.getContextPath()%>/images/<%=pclist.get(i).getProd_img()%>" alt="">
			</div>
			<div class="pc-card-body">
				<span class="pc-badge"><%if(pclist.get(i).getProd_name().contains("게이밍")){%>
					게이밍PC
				<%}else if(pclist.get(i).getProd_name().contains("사무용")){%>
					사무용PC
				<%}
				
				%></span>
				<strong class="pc-name"><%=pclist.get(i).getProd_name()%></strong>
				<span class="pc-spec"><%=pclist.get(i).getSpec_detail()%></span>
				<span class="pc-price"><%=df.format(pclist.get(i).getPrice())%><small> 원</small></span>
			</div>
		</a>
	<% }
   		}%>
	</div>
</section>
	
</div>
	<!-- 나머지 내용 -->
	<%-- [파트 3] 오른쪽 장바구니 칸 --%>
	<jsp:include page="/estimate/cartAside.jsp"/>
    
    <div style="min-height: 600px;"> 
   
   	<%
   	
   
   	
   	String order = "new";
   	
   	ArrayList<ProductBean> list = pdao.selectMainProduct();
   	
   	String requestFd = request.getContextPath();
   	
  
   	
   	
   	%>
   	
   	
   	<table class="prod-tbl">
   		<caption>
		<i class="bi bi-fire ic-fire"></i> 최신 등록 상품
		<a href="searchProduct.jsp" class="cap-more">전체 상품 보기 <i class="bi bi-chevron-right"></i></a>
		</caption>
		<thead>
   		<tr>
   			<td>카테고리코드</td>
   			<td>상품명</td>
   			<td>제조사</td>
   			<td>가격</td>
   			<td>세부스펙</td>
   			<td>이미지</td>
   			<td>구매</td>
   		</tr>
   		</thead>
   		
   		<tbody id="allProduct">
   		<%
   		if(list.size() == 0){
   			out.println("등록된 상품이 없습니다.");
   		}else{
   		for(int i=0; i<list.size(); i++){%>
   		<%
   			// [파트 3] 숨김 상품은 목록에 안 보이게
   			String prodStat = list.get(i).getProd_stat();
   			if(prodStat == null){
   				prodStat = "판매중";
   			}
   			if(prodStat.equals("숨김")){
   				continue;
   			}
   		%>
   		
   			
   			<tr>
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>"><%=list.get(i).getCategory_code() %></a></td>	
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>"><%=list.get(i).getProd_name() %></a></td>	
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>"><%=list.get(i).getCompany() %></a></td>	
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>"><%=df.format(list.get(i).getPrice())%></a></td>	
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>"><%=list.get(i).getSpec_detail() %></a></td>
   			<td><a href="productDetail.jsp?prod_num=<%=list.get(i).getProd_num()%>">
				<% if(list.get(i).getProd_img() != null){ %>
					<img src="<%=requestFd%>/images/<%=list.get(i).getProd_img()%>" width="200" height="200">
				<% }else{ %>
					이미지 없음
				<% } %></a>
				</td>
				<td>
				<%-- [파트 3] 판매중이고 재고 있을 때만 장바구니/구매 버튼 --%>
				<% if(prodStat.equals("판매중") && list.get(i).getStock() > 0){ %>
					<div class="prod-actions">
						<%-- [파트 3] 수량 하나로 장바구니 담기 / 바로 구매 (누른 버튼에 따라 동작) --%>
						<form method="post" action="cartAddMain.jsp" style="display:flex; align-items:center; gap:6px; margin:0;">
							<input type="number" name="qty" value="1" min="1" max="<%=list.get(i).getStock()%>"
								style="width:56px; padding:5px; border:1px solid #e5e7eb; border-radius:6px; text-align:center;">
							<input type="hidden" name="prod_num" value="<%=list.get(i).getProd_num()%>">
							<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
							<button type="submit" name="buy" value="yes" class="btn-buy">구매</button>
						</form>
					</div>
				<% }else if(prodStat.equals("판매중")){ %>
					<span style="color:#9ca3af; font-weight:700;">품절</span>
				<% }else{ %>
					<span style="color:#9ca3af; font-weight:700;"><%=prodStat %></span>
				<% } %>
				</td>
   			</tr>
   			 
   		<%}}%>
   		</tbody>
   		
   		
   	</table>
   	
    
    </div>
    
    <%@ include file="/common/footer.jsp" %>