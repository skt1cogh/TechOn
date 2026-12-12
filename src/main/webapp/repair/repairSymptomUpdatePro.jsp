<%@page import="repair.RepairDao"%>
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
	int repair_num = Integer.parseInt(request.getParameter("repair_num"));
	String symptom = request.getParameter("symptom");

	RepairDao rpdao = RepairDao.getInstance();
	int cnt = rpdao.updateSymptom(repair_num, mem_num, symptom);

	String msg;
	if(cnt > 0){
		msg = "고장 증상이 수정되었습니다.";
	}else{
		msg = "접수대기 상태인 본인 신청서만 수정할 수 있습니다.";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="repairView.jsp?repair_num=<%=repair_num%>";
</script>
