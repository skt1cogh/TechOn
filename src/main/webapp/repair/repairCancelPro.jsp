<%@page import="repair.RepairDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
list.jsp => repairCancelPro.jsp<br>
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
	int repair_num = Integer.parseInt(request.getParameter("repair_num"));

	RepairDao rpdao = RepairDao.getInstance();
	int cnt = rpdao.cancelRepair(repair_num, mem_num);

	String msg;
	if(cnt > 0){
		msg = "수리 신청이 취소되었습니다.";
	}else{
		msg = "접수대기 상태인 본인 내역만 취소할 수 있습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="list.jsp";
</script>