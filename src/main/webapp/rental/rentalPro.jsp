<%@page import="java.text.DecimalFormat"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
rental_main.jsp => rentalPro.jsp<br>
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
<jsp:useBean id="rb" class="rental.RentalBean"/>
<jsp:setProperty property="*" name="rb"/>
<%
	int mem_num = (Integer)session.getAttribute("mem_num");
	rb.setMem_num(mem_num);

	RentalDao rdao = RentalDao.getInstance();
	RentalBean pb = rdao.selectByProdNum(rb.getRental_prod_num());
	int days = rdao.getDays(rb.getStart_date(), rb.getEnd_date()); 

	DecimalFormat df = new DecimalFormat("###,###");
	String msg, url;
	if(pb == null || days < 1){
		msg = "대여 정보를 확인해 주세요.";
		url = "rental_main.jsp";
	}else{
		rb.setRental_cost(pb.getDay_price() * days);

		int cnt = rdao.insertRental(rb);
		if(cnt > 0){
			msg = days + "일, 총 " + df.format(rb.getRental_cost()) + "원으로 대여 신청이 완료되었습니다.";
			int rental_num = rdao.getLastRentalNum(mem_num);
			if(rental_num > 0){	
				url = "rentalView.jsp?rental_num=" + rental_num;
			}else{
				url = "list.jsp";
			}
		}else{
			msg = "대여 신청에 실패했습니다.";
			url = "rental_main.jsp";
		}
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>
