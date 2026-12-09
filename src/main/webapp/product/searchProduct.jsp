<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=12">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/searchProduct.css?v=1">

<%
	String keyword = request.getParameter("keyword");

	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = pdao.searchProductButton(keyword);
	
	DecimalFormat df = new DecimalFormat();
	
	String requestFd = request.getContextPath();
	
	
%>

<%@ include file="/common/header.jsp" %>

<div class="sp-layout">

	<!-- ========== 왼쪽: 검색 + 필터 ========== -->
	<aside class="sp-side">
		<div class="sp-box">
			<h2 class="sp-box-title">검색</h2>
			<div class="em-search-box sp-search">
				<form action="searchProduct.jsp" method="get">
					<input type="search" name="keyword" value="<%=keyword == null ? "" : keyword%>"
						placeholder="제품명, 모델명" aria-label="검색어">
					<button type="submit">검색</button>
				</form>
				<div id="searchResult" class="search-result"></div>
			</div>
		</div>

		<form class="sp-box sp-filter" action="searchProduct.jsp" method="get">
			<input type="hidden" name="keyword" value="<%=keyword == null ? "" : keyword%>">

			<h2 class="sp-box-title">카테고리</h2>
			<label class="sp-chk"><input type="checkbox" name="cat" value="CPU"> CPU</label>
			<label class="sp-chk"><input type="checkbox" name="cat" value="MAINBOARD"> MAINBOARD</label>
			<label class="sp-chk"><input type="checkbox" name="cat" value="GPU"> GPU</label>

			<h2 class="sp-box-title sp-gap">가격</h2>
			<div class="sp-price">
				<input type="number" name="min" placeholder="최소" aria-label="최소 가격">
				<span>~</span>
				<input type="number" name="max" placeholder="최대" aria-label="최대 가격">
			</div>

			<label class="sp-chk sp-gap"><input type="checkbox" name="excludeSoldOut" value="y"> 품절 상품 제외</label>
			<button type="submit" class="sp-btn-apply">필터 적용</button>
		</form>
	</aside>

	<!-- ========== 오른쪽: 검색 결과 표 ========== -->
	<section class="sp-main">
		<div class="sp-table-wrap">
			<table class="prod-tbl">
				<caption>
					'<span class="sp-kw"><%=keyword == null ? "" : keyword%></span>' 검색 결과
					<small class="sp-count"><%=plist.size()%>개</small>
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
					<td><%=plist.get(i).getProd_num() %></td>
					<td><%=plist.get(i).getCategory_code() %></td>
					<td><%=plist.get(i).getProd_name() %></td>
					<td><%=plist.get(i).getCompany() %></td>
					<td><%=df.format(plist.get(i).getPrice())%></td>
					<td><%=plist.get(i).getStock() %></td>
					<td><%=plist.get(i).getSpec_detail() %></td>
					<td>
						<% if(plist.get(i).getProd_img() != null){ %>
							<img src="<%=requestFd%>/images/<%=plist.get(i).getProd_img()%>" width="200" height="200">
						<% }else{ %>
							이미지 없음
						<% } %>
					</td>
					<td>
						<%-- [파트 3] 판매중이고 재고 있을 때만 버튼 --%>
						<% if(prodStat.equals("판매중") && plist.get(i).getStock() > 0){ %>
							<div class="prod-actions">
								<form method="post" action="cartAddMain.jsp">
									<input type="number" name="qty" value="1" min="1" max="<%=plist.get(i).getStock()%>"
										style="width:56px; padding:5px; margin-bottom:6px; border:1px solid #e5e7eb; border-radius:6px; text-align:center;">
									<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
									<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
								</form>
								<%-- [파트 3] 구매 : 장바구니에 담고 바로 주문서로 이동 --%>
								<form method="post" action="cartAddMain.jsp">
									<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
									<input type="hidden" name="qty" value="1">
									<input type="hidden" name="buy" value="yes">
									<button type="submit" class="btn-buy">구매</button>
								</form>
							</div>
						<% }else if(prodStat.equals("판매중")){ %>
							<span style="color:#9ca3af; font-weight:700;">품절</span>
						<% }else{ %>
							<span style="color:#9ca3af; font-weight:700;"><%=prodStat %></span>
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