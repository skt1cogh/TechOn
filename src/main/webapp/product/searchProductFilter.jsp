
<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String category = request.getParameter("category");
	String spec = request.getParameter("spec");
	String search = request.getParameter("search");
	
	System.out.println(search);
	System.out.println(spec);
	
	String requestFd = request.getContextPath();

	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = null;
	
	if(search!=""){
		plist = pdao.filterSearchProduct(category, spec, search);
	}else{	
		plist = pdao.filterSearchProduct(category, spec);	
	}
	

	DecimalFormat df = new DecimalFormat("###,###");
%>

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
	<td><%=plist.get(i).getCategory_code() %></td>
	<td><%=plist.get(i).getProd_name() %></td>
	<td><%=plist.get(i).getCompany() %></td>
	<td><%=df.format(plist.get(i).getPrice())%></td>
	<td><%=plist.get(i).getSpec_detail() %></td>
	<td>
		<% if(plist.get(i).getProd_img() != null){ %>
			<img src="<%=requestFd%>/images/<%=plist.get(i).getProd_img()%>" width="200" height="200">
		<% }else{ %>
			이미지 없음
		<% } %>
		</td>
		<td>
		<%-- [파트 3] 판매중이고 재고 있을 때만 장바구니/구매 버튼 --%>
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