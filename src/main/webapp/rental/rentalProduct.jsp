<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE", "ETC"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품", "기타"};

	String[] price = {"1", "2", "3"};
	String[] priceName = {"1만원 미만", "1만원 ~ 2만원", "2만원 이상"};

	String[] sorts = {"", "cheap", "expensive"};
	String[] sortName = {"최신등록순", "대여료 낮은순", "대여료 높은순"};

		String sel = request.getParameter("category_code");
	String selPrice = request.getParameter("price");
	String keyword = request.getParameter("keyword");
	String sort = request.getParameter("sort");
	if(sel == null){
		sel = "";
	}
	if(selPrice == null){
		selPrice = "";
	}
	if(keyword == null){
		keyword = "";
	}
	if(sort == null){
		sort = "";
	}

	RentalDao rdao = RentalDao.getInstance();
	ArrayList<RentalBean> plists = rdao.productSearch(sel, selPrice, keyword, sort);

	DecimalFormat df = new DecimalFormat("###,###");

	ArrayList<RentalBean> myLists = new ArrayList<RentalBean>();
	int ingCount = 0;
	int ingTotal = 0;
	if(session.getAttribute("mem_num") != null){
		int mem_num = (Integer)session.getAttribute("mem_num");
		ArrayList<RentalBean> rlists = rdao.getRentalList(mem_num);
		for(RentalBean rb : rlists){
			if(rb.getRental_status().equals("신청완료") || rb.getRental_status().equals("대여중")){
				ingCount++;
				ingTotal += rb.getRental_cost();
				if(myLists.size() < 3){
					myLists.add(rb);
				}
			}
		}
	}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 상품</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
</head>
<body>
<%@ include file="/common/header.jsp" %>

<div class="rental-container">
	<div class="sub-tab">
		<a class="on" href="rentalProduct.jsp">대여 상품</a>
		<a href="rental_main.jsp">대여 신청</a>
		<a href="list.jsp">내 대여 내역</a>
	</div>

	<div class="rp-wrap">
	<div class="rp-main">

	<form name="searchForm" action="rentalProduct.jsp" method="get">
	<div class="rental-card rp-filter">
		<h2>대여 상품 검색</h2>
		<table class="rp-filter-table">
			<tr>
				<th>분류</th>
				<td>
					<select name="category_code">
						<option value="">전체</option>
					<%
						for(int i=0; i<category.length; i++){
							if(category[i].equals(sel)){
					%>
						<option value="<%=category[i]%>" selected><%=categoryName[i]%></option>
					<%
							}else{
					%>
						<option value="<%=category[i]%>"><%=categoryName[i]%></option>
					<%
							}
						}
					%>
					</select>
				</td>
			</tr>
			<tr>
				<th>일일 대여료</th>
				<td>
					<select name="price">
						<option value="">전체</option>
					<%
						for(int i=0; i<price.length; i++){
							if(price[i].equals(selPrice)){
					%>
						<option value="<%=price[i]%>" selected><%=priceName[i]%></option>
					<%
							}else{
					%>
						<option value="<%=price[i]%>"><%=priceName[i]%></option>
					<%
							}
						}
					%>
					</select>
				</td>
			</tr>
			<tr>
				<th>모델명</th>
				<td><input type="text" name="keyword" value="<%=keyword%>" placeholder="대여할 제품의 모델명을 입력하세요"></td>
			</tr>
			<tr>
				<th>정렬</th>
				<td>
					<select name="sort">
					<%
						for(int i=0; i<sorts.length; i++){
							if(sorts[i].equals(sort)){
					%>
						<option value="<%=sorts[i]%>" selected><%=sortName[i]%></option>
					<%
							}else{
					%>
						<option value="<%=sorts[i]%>"><%=sortName[i]%></option>
					<%
							}
						}
					%>
					</select>
				</td>
			</tr>
		</table>
		<div class="button-row">
			<input type="submit" class="rental-btn" value="검색">
			<input type="button" class="btn-outline" value="초기화" onclick="location.href='rentalProduct.jsp'">
		</div>
	</div>
	</form>

	<div class="rental-card">
		<div class="rp-list-head">
			<h2>전체 대여 상품 <small>총 <%=plists.size()%>개</small></h2>
		</div>

			<table class="rp-prod-table">
				<tr>
					<th>상품번호</th>
					<th>분류</th>
					<th>모델명</th>
					<th>일일 대여료</th>
					<th>이미지</th>
					<th>대여 신청</th>
				</tr>
			<%
				if(plists.size() == 0){
					out.println("<tr><td colspan='6' class='empty-row'>조건에 맞는 대여 상품이 없습니다.</td></tr>");
				}
				for(RentalBean pb : plists){
					String cateName = pb.getCategory_code();
					for(int i=0; i<category.length; i++){
						if(category[i].equals(pb.getCategory_code())){
							cateName = categoryName[i];
						}
					}
			%>
				<tr>
					<td class="rp-num"><%=pb.getRental_prod_num()%></td>
					<td class="rp-cate"><%=cateName%></td>
					<td class="rp-name"><%=pb.getModel_name()%></td>
					<td class="rp-price"><b><%=df.format(pb.getDay_price())%></b>원 / 일</td>
					<td>
					<%
						if(pb.getRental_img() != null){
					%>
						<img class="rp-img" src="<%=request.getContextPath()%>/images/<%=pb.getRental_img()%>">
					<%
						}else{
					%>
						<div class="rp-img rp-noimg">사진 없음</div>
					<%
						}
					%>
					</td>
					<td>
					<%
						if(rdao.isRenting(pb.getRental_prod_num())){
					%>
						<span class="rp-soldout">SOLD OUT</span>
					<%
						}else{
					%>
						<a class="rp-rent-btn" href="rental_main.jsp?rental_prod_num=<%=pb.getRental_prod_num()%>">대여 신청</a>
					<%
						}
					%>
					</td>
				</tr>
			<%
				}
			%>
			</table>
		</div>

	</div><!-- rp-main -->

	<aside class="rental-card rp-side">
	<%
		if(session.getAttribute("mem_num") == null){
	%>
		<h2>내 대여 현황</h2>
		<div class="rp-side-empty">로그인하면 대여 현황을<br>볼 수 있어요</div>
		<a class="rp-side-btn" href="<%=request.getContextPath()%>/member/login.jsp">로그인</a>
	<%
		}else{
	%>
		<h2>내 대여 현황 <span class="rp-side-count"><%=ingCount%></span></h2>
		<%
			if(myLists.size() == 0){
		%>
		<div class="rp-side-empty">진행 중인 대여가 없어요</div>
		<%
			}else{
		%>
		<ul class="rp-side-list">
		<%
				for(RentalBean rb : myLists){
		%>
			<li>
				<span class="rp-side-status"><%=rb.getRental_status()%></span>
				<b><%=rb.getModel_name()%></b>
				<div class="rp-side-date"><%=rb.getStart_date()%> ~ <%=rb.getEnd_date()%></div>
				<div class="rp-side-cost"><%=df.format(rb.getRental_cost())%>원</div>
			</li>
		<%
				}
		%>
		</ul>
		<%
			}
		%>
		<div class="rp-side-total"><span>진행 중 대여료</span><b><%=df.format(ingTotal)%>원</b></div>
		<a class="rp-side-btn" href="rental_main.jsp">대여 신청하기</a>
		<a class="rp-side-btn ghost" href="list.jsp">내 대여 내역 보기</a>
	<%
		}
	%>
	</aside>
	</div><!-- rp-wrap -->
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>
