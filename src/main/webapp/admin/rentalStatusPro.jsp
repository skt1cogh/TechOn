<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
rentalDetail.jsp => rentalStatusPro.jsp<br>
<%
	request.setCharacterEncoding("UTF-8");

	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null){
%>
	<script type="text/javascript">
		alert("로그인 후 이용 가능합니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}
	if(!mem_id.equals("admin")){
%>
	<script type="text/javascript">
		alert("관리자만 이용할 수 있습니다.");
		location.href="<%=request.getContextPath()%>/main.jsp";
	</script>
<%
		return;
	}
	RentalDao rdao = RentalDao.getInstance();

	int rental_num = Integer.parseInt(request.getParameter("rental_num"));
	String rental_status = request.getParameter("rental_status");

	int cnt = rdao.updateStatus(rental_num, rental_status);

	String msg;
	if(cnt > 0){
		msg = "대여 상태가 '" + rental_status + "'(으)로 변경되었습니다.";
	}else{
		msg = "대여 상태 변경에 실패했습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="rentalDetail.jsp?rental_num=<%=rental_num%>";
</script>
																											