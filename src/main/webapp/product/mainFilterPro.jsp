<%@page import="product.SpecConfig"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<%
	String middle = request.getParameter("middle");
	String middleName = request.getParameter("middleName");

	String[] spec = SpecConfig.getSpec(middle);
%>

<table class = "spec-tbl">
	<caption><%=middleName%> 세부조건</caption>
	<%for(int i=0; i<spec.length; i++){
		String[] value = SpecConfig.getValue(middle, spec[i]);%>
		<tr>
			<td><%=spec[i] %></td>
			<% for(int j=0; j<value.length; j++){
				if(value[j].equals("기타")) continue;%>
		<td>
		<label class="em-fchk">
			<input type="checkbox" name="<%=spec[i]%>" value="<%=value[j]%>" class="value_checkbox">
			<span><%=value[j]%></span>
		</label>
		</td>
<% } %>
		</tr>
	<%}
	%>
	<tr>
		<td></td>
	</tr>


</table>


