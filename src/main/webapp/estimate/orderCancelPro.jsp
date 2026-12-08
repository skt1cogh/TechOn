<%@page import="estimate.OrderDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 주문 취소 --%>
orderDetail.jsp(order_num) => orderCancelPro.jsp<br>
<%
	// 로그인 확인
	if(session.getAttribute("mem_num") == null){
%>
		<script type="text/javascript">
			alert('로그인이 필요합니다.');
			location.href = "<%=request.getContextPath()%>/member/login.jsp";
		</script>
<%
		return;
	}
	int mem_num = (Integer)session.getAttribute("mem_num");

	int order_num = Integer.parseInt(request.getParameter("order_num"));

	OrderDao odao = OrderDao.getInstance();
	int cnt = odao.cancelOrder(order_num, mem_num);

	String msg, url;
	if(cnt > 0){
		msg = "주문이 취소되었습니다.";
	}else{
		msg = "취소할 수 없는 주문입니다.";
	}
	url = "orderDetail.jsp?order_num=" + order_num;
%>
<script type="text/javascript">
	alert('<%=msg%>');
	location.href = "<%=url%>";
</script>
