<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=16">

<%
	int prod_num = Integer.parseInt(request.getParameter("prod_num"));

	ProductDao pdao = ProductDao.getInstance();
	ProductBean pb = pdao.selectByNum(prod_num);

	DecimalFormat df = new DecimalFormat("#,###");

	// [파트 3] 숨김 상품은 목록에 안 보이게
	String prodStat = pb.getProd_stat();
	if(prodStat == null){
		prodStat = "판매중";
	}
%>

<%@ include file="/common/header.jsp" %>

<a href="javascript:history.back(1)">목록보기</a>
<div class="detail-wrap">
<table class="detail-layout">
	<tr>
		<td class="detail-img">
			<img alt="<%=pb.getProd_name()%>" src="<%=request.getContextPath()%>/images/<%=pb.getProd_img()%>">
		</td>
		<td class="detail-info">
			<table class="detail-table">
				<tr>
					<th>상품 카테고리</th>
					<td><span class="detail-badge"><%=pb.getCategory_code()%></span></td>
				</tr>
				<tr>
					<th>상품명</th>
					<td class="detail-name"><%=pb.getProd_name()%></td>
				</tr>
				<tr>
					<th>가격</th>
					<td class="detail-price"><%=df.format(pb.getPrice())%><span>원</span></td>
				</tr>
				<tr>
					<th>스펙</th>
					<td class="detail-spec">
					<%
						String spec = pb.getSpec_detail() == null ? "" : pb.getSpec_detail();
						for(String item : spec.split("\\|")){
							item = item.trim();
							if(item.isEmpty()) continue;
							String[] kv = item.split(":", 2);
					%>
						<div><span><%= kv.length == 2 ? kv[0].trim() : "" %></span><%= kv.length == 2 ? kv[1].trim() : item %></div>
					<% } %>
					</td>
				</tr>
				<tr>
					<th>구매</th>
					<td>
					<%-- [파트 3] 판매중이고 재고 있을 때만 장바구니/구매 버튼 --%>
					<% if(prodStat.equals("판매중") && pb.getStock() > 0){ %>
						<div class="detail-actions">
							<form method="post" action="cartAddMain.jsp" class="detail-cart-form">
								<input type="number" name="qty" value="1" min="1" max="<%=pb.getStock()%>" class="detail-qty">
								<input type="hidden" name="prod_num" value="<%=pb.getProd_num()%>">
								<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
							</form>
							<%-- [파트 3] 구매 : 장바구니에 담고 바로 주문서로 이동 --%>
							<form method="post" action="cartAddMain.jsp">
								<input type="hidden" name="prod_num" value="<%=pb.getProd_num()%>">
								<input type="hidden" name="qty" value="1">
								<input type="hidden" name="buy" value="yes">
								<button type="submit" class="btn-buy">구매</button>
							</form>
						</div>
						<p class="detail-stock">재고 <%=pb.getStock()%>개</p>
					<% }else if(prodStat.equals("판매중")){ %>
						<span class="detail-soldout">품절</span>
					<% }else{ %>
						<span class="detail-soldout"><%=prodStat %></span>
					<% } %>
					</td>
				</tr>
			</table>
		</td>
	</tr>
</table>
</div>

<%@ include file="/common/footer.jsp" %>