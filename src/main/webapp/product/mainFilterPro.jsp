<%@page import="product.SpecConfig"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<%
	String middle = request.getParameter("middle");

	String[] spec = SpecConfig.getSpec(middle);
%>

<table>
	<caption><%=middle%>세부조건</caption>
	<%for(int i=0; i<spec.length; i++){%>
		<tr>
			<td><%=spec[i] %></td>
		</tr>
	<%}
	%>
	<tr>
		<td></td>
	</tr>


</table>


<%for(int i=0; i<spec.length; i++){
	for(int j=0; j<spec[i].length(); j++){
		SpecConfig.getValue(middle, spec[i]);
	}
}%>