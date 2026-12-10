<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="product.SpecConfig" %>
<%
	request.setCharacterEncoding("UTF-8");
	String top = request.getParameter("top");
	String middle = request.getParameter("middle");
	String value  = request.getParameter("value");
	
	System.out.println(top+" "+middle+" "+value);

	
		if(top != null){
			String[] middles = SpecConfig.getMiddle(top);
			%>
			<div class="opts">
			<%		for(int i=0; i<middles.length; i++){ %>
						<label><input type="radio" name="middle" value="<%=middles[i]%>"><%=middles[i]%></label>  
			<%		} %>
		</div>
<%		} else if(value != null){
		String[] values = SpecConfig.getValue(middle, value);
	
%>
		<div class="opts">
<%		for(int i=0; i<values.length; i++){ %>
			<label><input type="radio" name="value" value="<%=values[i]%>"><%=values[i]%></label>
<%		} %>
		</div>
<%
	} else if(middle != null){
		String[] spec = SpecConfig.getSpec(middle);
%>
		<div class="opts">
<%		for(int i=0; i<spec.length; i++){ %>
			<label><input type="radio" name="spec" value="<%=spec[i]%>"><%=spec[i]%></label>
<%		} %>
		</div>
<%
	}
%>