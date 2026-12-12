<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	// 1) 조건 받기 (없으면 빈 값)
	String category = request.getParameter("category");
	String spec     = request.getParameter("spec");
	String search   = request.getParameter("search");
	String sort     = request.getParameter("sort");
	String pageNum  = request.getParameter("pageNum");
	if (category == null) category = "";
	if (spec == null)     spec = "";
	if (search == null)   search = "";
	if (sort == null)     sort = "";
	if (pageNum == null || pageNum.isEmpty()) pageNum = "1";
	search = search.trim();

	// 2) 가격 (없거나 숫자가 아니면 0 = 조건 없음)
	int minPrice = 0;
	int maxPrice = 0;
	try { minPrice = Integer.parseInt(request.getParameter("minPrice")); } catch (Exception e) {}
	try { maxPrice = Integer.parseInt(request.getParameter("maxPrice")); } catch (Exception e) {}

	// 3) 페이징 계산 (주문 내역과 같은 방식)
	int pageSize = 10;
	int currentPage = Integer.parseInt(pageNum);

	ProductDao pdao = ProductDao.getInstance();
	int count = pdao.countProductFilter(category, spec, search, minPrice, maxPrice);
	int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
	if (currentPage > pageCount && pageCount > 0) {
		currentPage = pageCount;
	}

	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow   = currentPage * pageSize;

	// 4) 이번 페이지 10개만 DB에서
	ArrayList<ProductBean> plist = pdao.sortProductFilter(sort, category, spec, search, minPrice, maxPrice, startRow, endRow);

	DecimalFormat df = new DecimalFormat("###,###");
	String requestFd = request.getContextPath();
%>
<%-- JS가 읽어 갈 페이지 정보 (화면에는 안 보임) --%>
<tr id="pageInfo" data-count="<%=count%>" data-page="<%=currentPage%>" data-pagecount="<%=pageCount%>" style="display:none"></tr>

<% for (int i = 0; i < plist.size(); i++) {
	ProductBean pb = plist.get(i);
	String prodStat = pb.getProd_stat(); 
	if (prodStat == null) prodStat = "판매중";
	String link = "productDetail.jsp?prod_num=" + pb.getProd_num();
%>
	<tr>
	<td><a href="<%=link%>"><%=pb.getCategory_code()%></a></td>
	<td><a href="<%=link%>"><%=pb.getProd_name()%></a></td>
	<td><a href="<%=link%>"><%=pb.getCompany()%></a></td>
	<td><a href="<%=link%>"><%=df.format(pb.getPrice())%></a></td>
	<td><a href="<%=link%>"><%=pb.getSpec_detail()%></a></td>
	<td><a href="<%=link%>">
		<% if (pb.getProd_img() != null) { %>
			<img src="<%=requestFd%>/images/<%=pb.getProd_img()%>" width="200" height="200">
		<% } else { %>
			이미지 없음
		<% } %>
	</a></td>
	<td>
		<%-- 판매중이고 재고 있을 때만 장바구니/구매 버튼 --%>
		<% if (prodStat.equals("판매중") && pb.getStock() > 0) { %>
			<div class="prod-actions">
				<form method="post" action="cartAddMain.jsp">
					<input type="number" name="qty" value="1" min="1" max="<%=pb.getStock()%>" class="sp-qty">
					<input type="hidden" name="prod_num" value="<%=pb.getProd_num()%>">
					<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
					<button type="submit" name="buy" value="yes" class="btn-buy">구매</button>
				</form>
			</div>
		<% } else if (prodStat.equals("판매중")) { %>
			<span class="sp-soldout">품절</span>
		<% } else { %>
			<span class="sp-soldout"><%=prodStat%></span>
		<% } %>
	</td>
	</tr>
<% } %>