
<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>




</script>
<%
	String category = request.getParameter("category");
	String spec = request.getParameter("spec");
	String search = request.getParameter("search");
	
	System.out.println(search);
	System.out.println(spec);
	
	String requestFd = request.getContextPath();

	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = null;
	
	

	if(category.equals("") && spec.equals("") && search.equals("")){ // 검색어와 카테고리 모두 값이없을때는 전체조회
		plist = pdao.selectAllProduct();
	} else if(!search.isEmpty() && !category.isEmpty()){ // 검색어와 분류 카테고리를 눌렀을때 + 스펙 ex) nvidia gpu
		plist = pdao.filterSearchProduct(category, spec, search);
	}else if(!search.isEmpty()){ // 검색어만 눌렀을 때
		plist = pdao.searchProductButton(search);	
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