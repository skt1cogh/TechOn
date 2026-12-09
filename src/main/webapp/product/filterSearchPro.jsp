<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String category = request.getParameter("category");
	String spec = request.getParameter("spec");
	String requestFd = request.getContextPath();
	
	System.out.println(category);
	System.out.println(spec);
	
	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = pdao.filterSearchProduct(category, spec);
	
	
%>

	<table border="1" width="1000" align="center">
   		<tr>
   			<td>상품번호</td>
   			<td>카테고리코드</td>
   			<td>상품명</td>
   			<td>제조사</td>
   			<td>가격</td>
   			<td>재고수량</td>
   			<td>세부스펙</td>
   			<td>이미지</td>
   			<td>장바구니</td>
   		</tr>
   		
   		
   		<%for(int i=0; i<plist.size(); i++){%>
   			<tr>
   			<td><%=plist.get(i).getProd_num() %></td>	
   			<td><%=plist.get(i).getCategory_code() %></td>	
   			<td><%=plist.get(i).getProd_name() %></td>	
   			<td><%=plist.get(i).getCompany() %></td>	
   			<td><%=plist.get(i).getPrice() %></td>	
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
				<% if(plist.get(i).getStock() > 0){ %>
					<div class="prod-actions">
						<form method="post" action="cartAddMain.jsp">
							<input type="number" name="qty" value="1" min="1" max="<%=plist.get(i).getStock()%>"
								style="width:56px; padding:5px; margin-bottom:6px; border:1px solid #e5e7eb; border-radius:6px; text-align:center;">
							<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
							<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
						</form>
						<form method="post" action="#">
							<input type="hidden" name="prod_num" value="<%=plist.get(i).getProd_num()%>">
							<button type="submit" class="btn-buy">구매</button>
						</form>
					</div>
				<% }else{ %>
					<span style="color:#9ca3af; font-weight:700;">품절</span>
				<% } %>
				</td>
   			</tr>
   		<%}%>
   			
   		
   	</table>
   	