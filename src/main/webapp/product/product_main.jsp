<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css">

    <%@ include file="/common/header.jsp" %>
    
  	<div class="em-page">                        

	<div class="em-search">                  
		<form action="searchProduct.jsp" method="get">    
			<input type="search" name="keyword" placeholder="찾는 제품이나 모델명을 입력하세요">
			<button type="submit" value="검색">검색</button>    
		</form>
	</div>

	<!-- 나머지 내용 -->
</div>
    
    <div style="min-height: 600px;"> 
   
   	<%
   	
   	ProductDao pdao = ProductDao.getInstance(); 
   	
   	ArrayList<ProductBean> list = pdao.selectAllProduct();
   	
   	String requestFd = request.getContextPath();
   	
   	
   	
   	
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
   		</tr>
   		
   		<tr>
   		<%for(int i=0; i<list.size(); i++){%>
   			<td><%=list.get(i).getProd_num() %></td>	
   			<td><%=list.get(i).getCategory_code() %></td>	
   			<td><%=list.get(i).getProd_name() %></td>	
   			<td><%=list.get(i).getCompany() %></td>	
   			<td><%=list.get(i).getPrice() %></td>	
   			<td><%=list.get(i).getStock() %></td>	
   			<td><%=list.get(i).getSpec_detail() %></td>
   			<td><img src="<%=requestFd%>/images/<%=list.get(i).getProd_img()%>" width="200" height="200"></td>	
   		<%}%>
   			
   		</tr>
   	</table>
   	
    
    </div>
    
    <%@ include file="/common/footer.jsp" %>