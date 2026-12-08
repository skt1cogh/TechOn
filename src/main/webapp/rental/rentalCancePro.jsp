<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
list.jsp => rentalCancelPro.jsp<br>
<%
	if(session.getAttribute("mem_num") == null){
%>
	<script type="text/javascript">
		alert("로그인 후 이용 가능합니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}

	int mem_num = (Integer)session.getAttribute("mem_num");
	int rental_num = Integer.parseInt(request.getParameter("rental_num"));

	RentalDao rdao = RentalDao.getInstance();
	int cnt = rdao.cancelRental(rental_num, mem_num); // 본인 + 신청완료 상태만 취소됨

	String msg;
	if(cnt > 0){
		msg = "대여 신청이 취소되었습니다.";
	}else{
		msg = "신청완료 상태인 본인 내역만 취소할 수 있습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="list.jsp";
</script>
