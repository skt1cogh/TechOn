<%@page import="repair.RepairDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
repair_main.jsp => repairPro.jsp<br>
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
%>
<jsp:useBean id="rb" class="repair.RepairBean"/>
<jsp:setProperty property="*" name="rb"/>
<%
	int mem_num = (Integer)session.getAttribute("mem_num");
	rb.setMem_num(mem_num);

	RepairDao rpdao = RepairDao.getInstance();
	int cnt = rpdao.insertRepair(rb);

	String msg, url;
	if(cnt > 0){
		msg = "수리 신청이 완료되었습니다. 진단 후 수리 비용을 안내해 드립니다.";
		url = "list.jsp";
	}else{
		msg = "수리 신청에 실패했습니다.";
		url = "repair_main.jsp";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>