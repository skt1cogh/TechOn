<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
cartList.jsp([견적서 저장] 버튼, est_title) => estimateSavePro.jsp<br>
<!-- 장바구니에 담은 상품을 estimate, estimate_item 테이블에 삽입하기 -->

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	request.setCharacterEncoding("UTF-8");

	String msg, url;

	// 회원 번호
	// TODO: 파트 1 로그인이 완성되면 세션(loginMember)에서 꺼내도록 바꾸기
	int mem_num = 1; // 테스트용 회원

	String est_title = request.getParameter("est_title");
	if(est_title == null || est_title.equals("")){
		est_title = "내 견적서";
	}
 
	if(cart.getAllProducts().size() == 0){ // 장바구니가 비어 있으면
		msg = "장바구니가 비어 있습니다.";
		url = "cartList.jsp";
	}else{
		EstimateDao edao = EstimateDao.getInstance();
		int cnt = edao.insertEstimate(mem_num, est_title, cart.getAllProducts());

		if(cnt != -1){
			msg = "견적서를 저장했습니다.";
			url = "cartList.jsp"; // 6단계에서 내 견적서 목록(estimateList.jsp)으로 바꾸기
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
