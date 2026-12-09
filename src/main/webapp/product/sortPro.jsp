<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String sort = request.getParameter("sort");

	
	
	ProductDao pdao = ProductDao.getInstance();  
	ArrayList<ProductBean> plist = pdao.sortProduct(sort);  
	
	DecimalFormat df = new DecimalFormat();
	
	String requestFd = request.getContextPath();
%>

<%for(int i=0; i<plist.size(); i++){%>
   			<tr>
   			<td><%=plist.get(i).getProd_num() %></td>	
   			<td><%=plist.get(i).getCategory_code() %></td>	
   			<td><%=plist.get(i).getProd_name() %></td>	
   			<td><%=plist.get(i).getCompany() %></td>	
   			<td><%=df.format(plist.get(i).getPrice())%></td>	
   			<td><%=plist.get(i).getStock() %></td>	
   			<td><%=plist.get(i).getSpec_detail() %></td>
   			<td><img src="<%=requestFd%>/images/<%=plist.get(i).getProd_img()%>" width="200" height="200"></td>
			<td>
			<div class="prod-actions">
				<form method="post" action="cartAddMain.jsp">
					<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
					<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
				</form>
				<form method="post" action="#">
					<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
					<button type="submit" class="btn-buy">구매</button>
				</form>
			</div>
			</td>
   			</tr>
   		<%}%>