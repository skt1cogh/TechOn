<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="repair.RepairBean"%>
<%@page import="repair.RepairDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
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

	RepairDao rpdao = RepairDao.getInstance();
	ArrayList<RepairBean> lists = rpdao.getRepairList(mem_num);

	DecimalFormat df = new DecimalFormat("###,###");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 내 수리 내역</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<script type="text/javascript">
	function checkCancel(repair_num){
		var answer = confirm("수리 신청을 취소하시겠습니까?");
		if(answer){
			location.href = "repairCancelPro.jsp?repair_num=" + repair_num;
		}
	}
	function checkPay(repair_num, costText){
		var answer = confirm("수리 비용 " + costText + "원을 결제하시겠습니까?");
		if(answer){
			location.href = "repairOrderPro.jsp?repair_num=" + repair_num;
		}
	}
</script>
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>

<div class="rental-container">
	<div class="sub-tab">
		<a href="repair_main.jsp">수리 신청</a>
		<a class="on" href="list.jsp">내 수리 내역</a>
	</div>
	<h1>내 수리 내역</h1>
	<p class="page-desc">신청한 수리의 진행 상태와 진단 결과를 확인하세요.</p>

	<div class="rental-card">
		<p class="list-count">총 <b><%=lists.size()%></b>건</p>
		<table class="rental-list-table">
			<tr>
				<th>번호</th>
				<th>기기</th>
				<th>모델명</th>
				<th>방법</th>
				<th>수리 비용</th>
				<th>상태</th>
				<th>신청일</th>
				<th>신청서</th>
				<th>신청 취소 / 결제</th>
			</tr>
		<%
			if(lists.size() == 0){
				out.println("<tr><td colspan=9 class='empty-row'>신청한 수리 내역이 없습니다.</td></tr>");
			}else{
				for(RepairBean rb : lists){
					String status = rb.getRepair_status();
					String statusClass = "completed";
					if(status.equals("접수대기") || status.equals("검토중")){
						statusClass = "waiting";
					}else if(status.equals("수리중") || status.equals("진단완료")){
						statusClass = "renting";
					}

					String costStr = df.format(rb.getRepair_cost());
		%>
			<tr>
				<td><%=rb.getRepair_num()%></td>
				<td><%=rb.getRepair_category()%></td>
				<td><a class="model-link" href="repairView.jsp?repair_num=<%=rb.getRepair_num()%>"><%=rb.getModel_name()%></a></td>
				<td><%=rb.getRepair_method()%></td>
				<td>
				<%
					if(rb.getRepair_cost() == 0){
						out.print("견적 대기");
					}else{
						out.print(costStr + "원");
					}
				%>
				</td>
				<td><span class="rental-status <%=statusClass%>"><%=status%></span></td>
				<td><%=rb.getReg_date()%></td>
				<td><input type="button" value="보기" class="btn-small btn-view" onclick="location.href='repairView.jsp?repair_num=<%=rb.getRepair_num()%>'"></td>
				<td>
				<%
					if("접수대기".equals(status)){
				%>
					<input type="button" value="취소" class="btn-small" onclick="checkCancel('<%=rb.getRepair_num()%>')">
				<%
					}else if("진단완료".equals(status) && rb.getRepair_cost() > 0){
				%>
					<input type="button" value="결제하기" class="btn-small btn-view" onclick="checkPay('<%=rb.getRepair_num()%>', '<%=costStr%>')">
				<%
					}else if("결제 완료".equals(status)){
				%>
					<input type="button" value="결제 완료" class="btn-small" disabled>
				<%
					}else{
						out.print("-");
					}
				%>
				</td>
			</tr>
		<%
				}
			}
		%>
		</table>
	</div>

	<div class="button-row">
		<a class="rental-btn" href="repair_main.jsp">수리 신청하기</a>
	</div>
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>