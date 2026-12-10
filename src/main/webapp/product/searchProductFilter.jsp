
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
		<% if(plist.get(i).getStock() > 0){ %>
			<div class="prod-actions">
				<form method="post" action="cartAddMain.jsp">
					<input type="number" name="qty" value="1" min="1" max="<%=plist.get(i).getStock()%>" class="sp-qty">
					<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
					<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
				</form>
				<form method="post" action="#">
					<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
					<button type="submit" class="btn-buy">구매</button>
				</form>
			</div>
		<% }else{ %>
			<span class="sp-soldout">품절</span>
		<% } %>
	</td>
	</tr>
<%}%>