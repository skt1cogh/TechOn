<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@page import="repair.RepairBean"%>
<%@page import="repair.RepairDao"%>
<%@page import="estimate.OrderDao"%>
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
	String numParam = request.getParameter("repair_num");

	if(numParam == null || numParam.trim().equals("")){
%>
	<script type="text/javascript">
		alert("잘못된 접근입니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	int repair_num = 0;
	try {
		repair_num = Integer.parseInt(numParam.trim());
	} catch (NumberFormatException e) {
%>
	<script type="text/javascript">
		alert("올바르지 않은 수리 번호입니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	RepairDao rpdao = RepairDao.getInstance();
	RepairBean rb = rpdao.selectByRepairNum(repair_num);

	String msg = "결제 처리에 실패했습니다.";
	String url = "list.jsp";

	if(rb == null || rb.getMem_num() != mem_num){
		msg = "본인의 수리 내역만 결제할 수 있습니다.";
	}else if("결제 완료".equals(rb.getRepair_status())){
		msg = "이미 결제가 완료된 수리 내역입니다.";
	}else if("취소".equals(rb.getRepair_status())){
		msg = "취소된 수리 내역은 결제할 수 없습니다.";
	}else if(!"진단완료".equals(rb.getRepair_status()) || rb.getRepair_cost() <= 0){
		msg = "진단 완료 및 수리 비용 안내 후 결제할 수 있습니다.";
	}else{
		MemberDao mdao = MemberDao.getInstance();
		MemberBean mb = mdao.selectMemberByNum(mem_num);

		String receiver = (mb != null && mb.getName() != null) ? mb.getName() : "";
		String phone = (mb != null && mb.getPhone() != null) ? mb.getPhone() : "";
		String address = (mb != null && mb.getAddress() != null) ? mb.getAddress() : "";

		OrderDao odao = OrderDao.getInstance();
		int orderCnt = odao.insertRepairOrder(
			mem_num,
			receiver,
			phone,
			address,
			rb.getRepair_cost()
		);

		if(orderCnt > 0){
			int payCnt = rpdao.payRepair(repair_num, mem_num);
			if(payCnt > 0){
				msg = "결제를 완료 했습니다.";
			}else{
				msg = "결제 상태 변경에 실패했습니다.";
			}
		}
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>