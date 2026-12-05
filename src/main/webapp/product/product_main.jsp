<%@page import="product.ProductBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%@ include file="/common/header.jsp" %>
    
    <div style="min-height: 600px;"> 
   
   	<%
   	
   	ProductDao pdao = ProductDao.getInstance(); 
   	
   	ArrayList<ProductBean> list = pdao.selectAllProduct();
   	
   	
   	
   	
   	%>
   	
   	
   	<table>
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
   			<td><%=list.get(i).getSpec_detail() %></td>	
   		<%}%>
   			
   		</tr>
   	</table>
   	
    
    </div>
    
    <%@ include file="/common/footer.jsp" %>