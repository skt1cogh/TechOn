<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	String search = request.getParameter("search");

	ProductDao pdao = ProductDao.getInstance();
	
	ArrayList<ProductBean> plist = pdao.searchProductKeyUp(search); 
	
	DecimalFormat df = new DecimalFormat();
	
	String requestFd = request.getContextPath();
%>

<% for(int i=0; i<plist.size(); i++){ %>
	<%
		// [파트 3] 숨김 상품은 검색 결과에 안 보이게
		if("숨김".equals(plist.get(i).getProd_stat())){
			continue;
		}
	%>
	<a class="search-item" href="productDetail.jsp?prod_num=<%=plist.get(i).getProd_num()%>">
		<img src="<%=requestFd%>/images/<%=plist.get(i).getProd_img()%>">
		<span class="name"><%=plist.get(i).getProd_name()%></span>
		<span class="price"><%=df.format(plist.get(i).getPrice())%>원</span>
	</a>
<% } %>