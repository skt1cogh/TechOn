<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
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
	String numParam = request.getParameter("rental_num");

	if(numParam == null || numParam.trim().equals("")){
%>
	<script type="text/javascript">
		alert("잘못된 접근입니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	int rental_num = 0;
	try {
		rental_num = Integer.parseInt(numParam.trim());
	} catch (NumberFormatException e) {
%>
	<script type="text/javascript">
		alert("올바르지 않은 대여 번호입니다.");
		location.href="list.jsp";
	</script>
<%
		return;
	}

	RentalDao rdao = RentalDao.getInstance();
	RentalBean rb = rdao.selectByRentalNum(rental_num);

	String msg = "결제 처리에 실패했습니다.";
	String url = "list.jsp";

	if(rb == null || rb.getMem_num() != mem_num){
		msg = "본인의 대여 내역만 결제할 수 있습니다.";
	}else if("결제 완료".equals(rb.getRental_status())){
		msg = "이미 결제가 완료된 내역입니다.";
	}else if("취소".equals(rb.getRental_status())){
		msg = "취소된 대여 내역은 결제할 수 없습니다.";
	}else if(!"신청완료".equals(rb.getRental_status())){
		msg = "현재 상태에서는 결제할 수 없습니다.";
	}else{
		OrderDao odao = OrderDao.getInstance();
		int orderCnt = odao.insertRentalOrder(
			mem_num,
			rb.getName(),
			rb.getPhone(),
			rb.getAddress(),
			rb.getRental_cost()
		);

		if(orderCnt > 0){
			int payCnt = rdao.payRental(rental_num, mem_num);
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