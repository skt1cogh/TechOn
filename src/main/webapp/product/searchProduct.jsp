<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=12">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/searchProduct.css?v=6">
<style type="text/css">
	a,a:visited {
    color: inherit;         
    text-decoration: none;
}
</style>

<%
	String keyword = request.getParameter("keyword");
	if (keyword == null) keyword = "";

	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = null;

	plist = pdao.searchProductButton(keyword);

	DecimalFormat df = new DecimalFormat("###,###");

	String requestFd = request.getContextPath();
	
	
	String pc = request.getParameter("pc");
	if ("pc".equals(pc)) {
		plist = pdao.selectByCategory("pc");
	}
%>



<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
$(document).ready(function(){

	var middle = "";
	var middleName = "";
	var s = "";
	var filterList = "";

	$(".cate_btn").click(function(){
		
		$(".cate_btn").removeClass("on");
		$(this).addClass("on");         

		middle = $(this).val();
		middleName = $(this).text();

		$.ajax({
			url : "mainFilterPro.jsp",
			data : {middle : $(this).val(),
				middleName : $(this).text()},
			success : function(result){
				$("#mainFilterBody").html(result);
				$("#mainFilterBody").show();
				$("#mainFilter").show();
			},
		});
	}); // cate_btn 필터기능


	$("#filterSearch").click(function(){
		
		filterList = "";
		
		s = $("input[type=search]").val();

		

		$(".value_checkbox:checked").each(function(){
			if(filterList != ""){
				filterList += "|";
			}
			filterList += $(this).attr("name") + ":" + $(this).val();
		});

		$.ajax({
			url : "searchProductFilter.jsp",    
			data : {spec : filterList,
					category : middle,
					search : s},
			success : function(result){
				$("#allProduct").html(result);
				$("#resultTitle").text("검색 결과");
				$("#resultCount").text($("#allProduct tr").length + "개");   
			},
		});
	}); // 선택 상품보기(필터기능)


	$("#filterReset").click(function(){
		
		$(".cate_btn").removeClass("on");
		
		$("input[name=keyword]").val("");       
		
		       
		
		$("#searchResult").empty().hide();      

		$(".value_checkbox").prop("checked", false);

		$("#filterResult").empty();
		
		$("#mainFilterBody").empty().hide();
		
		middle = "";         
		middleName = "";
		filterList = "";
		s = "";

	}); // 필터 초기화
	
	$("select[name=sort]").on("change", function(){
		
		
		
		
		$.ajax({
			url : "sortPro.jsp",
			data : {sort : $(this).val(),
					middle : middle,
					search : s,
					spec : filterList},
			success : function(result){
				$("#allProduct").html(result);
			},

		});
		
	}); // 정렬


	

}); // document ready
</script>

<%@ include file="/common/header.jsp" %>

<div class="sp-layout">

	<!-- ========== 왼쪽: 검색 + 카테고리 + 스펙 필터 ========== -->
		<aside class="sp-side">

		<div class="sp-box sp-finder">

			<!-- 검색 (박스 안 입력칸) -->
			<div class="em-search-box sp-search">
				<form action="searchProduct.jsp" method="get">
					<input type="search" name="keyword" value="<%=keyword%>" placeholder="제품,모델,제조사 검색" aria-label="검색어">
					<button type="submit" aria-label="검색">
						<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
							stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
							<circle cx="11" cy="11" r="7"></circle><path d="M20 20l-3.5-3.5"></path>
						</svg>
					</button>
				</form>
				<div id="searchResult" class="search-result"></div>
			</div>

			<!-- 카테고리 -->
			<h2 class="sp-box-title sp-finder-title">카테고리</h2>
			
			<button value="pc" class="cate_btn pc-btn">PC본체</button>

			<details class="sp-acc" open>
				<summary>PC부품</summary>
				<div class="sp-sub">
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
			</details>

			<details class="sp-acc">
				<summary>가전제품</summary>
				<div class="sp-sub">
					<button value="washer" class="cate_btn">세탁기</button>
					<button value="vacuum" class="cate_btn">청소기</button>
					<button value="fridge" class="cate_btn">냉장고</button>
					<button value="microwave" class="cate_btn">전자레인지</button>
					<button value="tv" class="cate_btn">TV</button>
					<button value="ricecooker" class="cate_btn">밥솥</button>
				</div>
			</details>

			<details class="sp-acc">
				<summary>모바일</summary>
				<div class="sp-sub">
					<button value="phone" class="cate_btn">휴대폰</button>
					<button value="tablet" class="cate_btn">태블릿</button>
					<button value="smartwatch" class="cate_btn">스마트워치</button>
					<button value="laptop" class="cate_btn">노트북</button>
					<button value="earbuds" class="cate_btn">이어버드</button>
				
				</div>
			</details>
		</div>

		<!-- 스펙 필터 (카테고리 누르면 나타남) -->
		<div id="mainFilter" class="sp-box sp-spec">
			<div id="mainFilterBody"></div>
			<div class="sp-spec-btns">
				<button type="button" class="sp-btn-apply" id="filterSearch">필터 검색</button>
				<button type="button" class="sp-btn-ghost" id="filterReset">초기화</button>
			</div>
		</div>
	</aside>

	<!-- ========== 오른쪽: 필터 결과 + 검색 결과 ========== -->
	<section class="sp-main">

		

		<div class="sp-table-wrap">
			<table class="prod-tbl">
				<caption>
				<span id="resultTitle">'<span class="sp-kw"><%=keyword%></span>' 검색 결과</span>
				<small class="sp-count" id="resultCount"><%=plist.size()%>개</small>
				
			
				<select name="sort" class="prod-sort">
					<option value="">정렬</option>
					<option value="new">최신등록순</option>
					<option value="expensive">가격높은순</option>
					<option value="cheap">가격낮은순</option>
				</select>

				</caption>
				<thead>
				<tr>
					
					<td>카테고리</td>
					<td>상품명</td>
					<td>제조사</td>
					<td>가격</td>
					<td>세부스펙</td>
					<td>이미지</td>
					<td>구매</td>
				</tr>
				</thead>
				<tbody id="allProduct">
				<%for(int i=0; i<plist.size(); i++){%>
					<%
						// [파트 3] 숨김 상품은 목록에 안 보이게
						String prodStat = plist.get(i).getProd_stat();
						if(prodStat == null){
							prodStat = "판매중";
						}
						if(prodStat.equals("숨김")){
							continue;
						}
					%>
					<tr>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>"><%=plist.get(i).getCategory_code() %></a></td>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>"><%=plist.get(i).getProd_name() %></a></td>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>"><%=plist.get(i).getCompany() %></a></td>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>"><%=df.format(plist.get(i).getPrice())%></a></td>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>"><%=plist.get(i).getSpec_detail() %></a></td>
					<td><a href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>">
						<% if(plist.get(i).getProd_img() != null){ %>
							<img src="<%=requestFd%>/images/<%=plist.get(i).getProd_img()%>" width="200" height="200">
						<% }else{ %>
							이미지 없음
						<% } %>
						</a>
					</td>
					<td>
						<%-- [파트 3] 판매중이고 재고 있을 때만 버튼 --%>
						<% if(prodStat.equals("판매중") && plist.get(i).getStock() > 0){ %>
							<div class="prod-actions">
								<%-- [파트 3] 수량 하나로 장바구니 담기 / 바로 구매 (누른 버튼에 따라 동작) --%>
								<form method="post" action="cartAddMain.jsp" style="display:flex; align-items:center; gap:6px; margin:0;">
									<input type="number" name="qty" value="1" min="1" max="<%=plist.get(i).getStock()%>" class="sp-qty">
									<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
									<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
									<button type="submit" name="buy" value="yes" class="btn-buy">구매</button>
								</form>
							</div>
							<% }else if(prodStat.equals("판매중")){ %>
								<span class="sp-soldout">품절</span>
							<% }else{ %>
								<span class="sp-soldout"><%=prodStat %></span>
						<% } %>
					</td>
					</tr>
				<%}%>
				</tbody>
			</table>

			<% if (plist.size() == 0) { %>
				<p class="sp-empty">검색 결과가 없습니다.</p>
			<% } %>
		</div>
	</section>
</div>

<!-- 나머지 내용 -->
<%-- [파트 3] 오른쪽 장바구니 칸 --%>
<jsp:include page="/estimate/cartAside.jsp"/>