<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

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
	String rental_note = request.getParameter("rental_note");

	RentalDao rdao = RentalDao.getInstance();
	int cnt = rdao.updateRentalNote(rental_num, mem_num, rental_note);

	String msg;
	if(cnt > 0){
		msg = "요청사항이 수정되었습니다.";
	}else{
		msg = "신청완료 상태인 본인 신청서만 수정할 수 있습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="rentalView.jsp?rental_num=<%=rental_num%>";
</script>
