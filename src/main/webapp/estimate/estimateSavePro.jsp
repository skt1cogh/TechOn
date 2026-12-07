<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 견적서 저장 --%>
cartList.jsp([견적서 저장] 버튼, est_title) => estimateSavePro.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	request.setCharacterEncoding("UTF-8");

	String msg, url;

	int mem_num = 1;

	String est_title = request.getParameter("est_title");
	if(est_title == null || est_title.equals("")){
		est_title = "내 견적서";
	}

	if(cart.getAllProducts().size() == 0){
		msg = "장바구니가 비어 있습니다.";
		url = "cartList.jsp";
	}else{
		EstimateDao edao = EstimateDao.getInstance();
		int cnt = edao.insertEstimate(mem_num, est_title, cart.getAllProducts());

		if(cnt != -1){
			msg = "견적서를 저장했습니다.";
			url = "estimateList.jsp";
			cart.removeAllProduct();
		}else{
			msg = "견적서 저장에 실패했습니다.";
			url = "cartList.jsp";
		}
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href = "<%=url%>";
</script>
