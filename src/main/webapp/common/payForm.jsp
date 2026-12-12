<%@page import="estimate.CartItem"%>
<%@page import="java.util.Vector"%>
<%@page import="estimate.CartBean"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@page import="repair.RepairBean"%>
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
	String type = request.getParameter("type");
	if(type == null){
		type = "";
	}

	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.selectMemberByNum(mem_num);

	String pageTitle = "결제하기";
	String itemTitle = "";
	String itemSub = "";
	int amount = 0;
	String actionUrl = "";
	String cancelUrl = request.getContextPath() + "/main.jsp";

	String singleHiddenName = "";
	int singleHiddenValue = 0;

	String receiver = mb != null && mb.getName() != null ? mb.getName() : "";
	String phone = mb != null && mb.getPhone() != null ? mb.getPhone() : "";
	String address = mb != null && mb.getAddress() != null ? mb.getAddress() : "";

	Vector<CartItem> productItems = null;

	if("repair".equals(type)){
		String numParam = request.getParameter("repair_num");
		int repair_num = (numParam != null && !numParam.trim().equals("")) ? Integer.parseInt(numParam.trim()) : 0;

		RepairDao rpdao = RepairDao.getInstance();
		RepairBean rb = rpdao.selectByRepairNum(repair_num);

		if(rb == null || rb.getMem_num() != mem_num){
%>
		<script type="text/javascript">
			alert("본인의 수리 내역만 결제할 수 있습니다.");
			location.href="<%=request.getContextPath()%>/repair/list.jsp";
		</script>
<%
			return;
		}
		if(!"진단완료".equals(rb.getRepair_status()) || rb.getRepair_cost() <= 0){
%>
		<script type="text/javascript">
			alert("결제 가능한 진단완료 상태가 아닙니다.");
			location.href="<%=request.getContextPath()%>/repair/list.jsp";
		</script>
<%
			return;
		}

		pageTitle = "수리 비용 결제";
		itemTitle = rb.getRepair_category() + " - " + rb.getModel_name();
		itemSub = "수리 방법: " + rb.getRepair_method() + " / 신청번호 #" + rb.getRepair_num();
		amount = rb.getRepair_cost();
		actionUrl = request.getContextPath() + "/repair/repairOrderPro.jsp";
		singleHiddenName = "repair_num";
		singleHiddenValue = rb.getRepair_num();
		cancelUrl = request.getContextPath() + "/repair/list.jsp";

	}else if("rental".equals(type)){
		String numParam = request.getParameter("rental_num");
		int rental_num = (numParam != null && !numParam.trim().equals("")) ? Integer.parseInt(numParam.trim()) : 0;

		RentalDao rdao = RentalDao.getInstance();
		RentalBean rb = rdao.selectByRentalNum(rental_num);

		if(rb == null || rb.getMem_num() != mem_num){
%>
		<script type="text/javascript">
			alert("본인의 대여 내역만 결제할 수 있습니다.");
			location.href="<%=request.getContextPath()%>/rental/list.jsp";
		</script>
<%
			return;
		}
		if(!"신청완료".equals(rb.getRental_status()) || rb.getRental_cost() <= 0){
%>
		<script type="text/javascript">
			alert("결제 가능한 신청완료 상태가 아닙니다.");
			location.href="<%=request.getContextPath()%>/rental/list.jsp";
		</script>
<%
			return;
		}

		pageTitle = "대여 비용 결제";
		itemTitle = rb.getModel_name();
		itemSub = "대여 기간: " + rb.getStart_date() + " ~ " + rb.getEnd_date() + " (" + rb.getRental_method() + ") / 신청번호 #" + rb.getRental_num();
		amount = rb.getRental_cost();
		actionUrl = request.getContextPath() + "/rental/rentalOrderPro.jsp";
		singleHiddenName = "rental_num";
		singleHiddenValue = rb.getRental_num();
		cancelUrl = request.getContextPath() + "/rental/list.jsp";

	}else if("product".equals(type)){
		CartBean cart = (CartBean)session.getAttribute("cart");
		productItems = (cart != null) ? cart.getAllProducts() : new Vector<CartItem>();

		if(productItems.size() == 0){
%>
		<script type="text/javascript">
			alert("장바구니가 비어 있습니다.");
			location.href="<%=request.getContextPath()%>/estimate/cartList.jsp";
		</script>
<%
			return;
		}

		for(CartItem item : productItems){
			amount += item.getTotalPrice();
		}

		String paramReceiver = request.getParameter("receiver");
		String paramPhone = request.getParameter("phone");
		String paramAddress = request.getParameter("address");
		if(paramReceiver != null && !paramReceiver.trim().equals("")){
			receiver = paramReceiver.trim();
		}
		if(paramPhone != null && !paramPhone.trim().equals("")){
			phone = paramPhone.trim();
		}
		if(paramAddress != null && !paramAddress.trim().equals("")){
			address = paramAddress.trim();
		}

		pageTitle = "상품 주문 결제";
		if(productItems.size() == 1){
			itemTitle = productItems.get(0).getProd_name();
			itemSub = "수량: " + productItems.get(0).getQty() + "개";
		}else{
			itemTitle = productItems.get(0).getProd_name() + " 외 " + (productItems.size() - 1) + "건";
			itemSub = "총 " + productItems.size() + "개 품목";
		}
		actionUrl = request.getContextPath() + "/estimate/orderPro.jsp";
		cancelUrl = request.getContextPath() + "/estimate/orderForm.jsp";

	}else{
%>
	<script type="text/javascript">
		alert("잘못된 결제 요청입니다.");
		location.href="<%=request.getContextPath()%>/main.jsp";
	</script>
<%
		return;
	}

	DecimalFormat df = new DecimalFormat("###,###");
	String amountStr = df.format(amount);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - <%=pageTitle%></title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental.css">
<style>
	.pay-grid {
		display: flex;
		gap: 24px;
		align-items: flex-start;
	}
	.pay-left {
		flex: 1.4;
	}
	.pay-right {
		flex: 1;
	}
	.pay-method-box label {
		display: block;
		padding: 12px 14px;
		border: 1px solid #dee2e6;
		border-radius: 6px;
		margin-bottom: 10px;
		cursor: pointer;
		background: #fff;
	}
	.pay-item-list {
		margin: 8px 0 0;
		padding-left: 18px;
		color: #495057;
	}
	.pay-item-list li {
		margin-bottom: 4px;
	}
	.pay-summary-row {
		display: flex;
		justify-content: space-between;
		margin-bottom: 12px;
		color: #495057;
	}
	.pay-total-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 14px;
		border-top: 1px solid #dee2e6;
		margin-top: 14px;
		font-size: 18px;
		font-weight: bold;
	}
	.pay-total-row strong {
		color: #3269bd;
		font-size: 22px;
	}
</style>
<script type="text/javascript">
	function checkPay(){
		var methods = document.getElementsByName("pay_method");
		var selected = false;
		for(var i = 0; i < methods.length; i++){
			if(methods[i].checked){
				selected = true;
				break;
			}
		}
		if(!selected){
			alert("결제 수단을 선택해 주세요.");
			return false;
		}
		return confirm("총 <%=amountStr%>원을 결제하시겠습니까?");
	}
</script>
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>

<div class="rental-container">
	<h1><%=pageTitle%></h1>
	<p class="page-desc">주문·결제 정보를 확인한 뒤 결제를 진행해 주세요.</p>

	<form name="payForm" method="post" action="<%=actionUrl%>" onsubmit="return checkPay()">
<%
	if("product".equals(type)){
%>
		<input type="hidden" name="receiver" value="<%=receiver%>">
		<input type="hidden" name="phone" value="<%=phone%>">
		<input type="hidden" name="address" value="<%=address%>">
<%
	}else if(!singleHiddenName.equals("")){
%>
		<input type="hidden" name="<%=singleHiddenName%>" value="<%=singleHiddenValue%>">
<%
	}
%>

		<div class="pay-grid">
			<div class="pay-left">
				<div class="rental-card">
					<h2>주문 항목 정보</h2>
					<table class="detail-table">
						<tr><th>항목명</th><td><b><%=itemTitle%></b></td></tr>
						<tr>
							<th>상세 정보</th>
							<td>
								<%=itemSub%>
<%
	if("product".equals(type) && productItems != null){
%>
								<ul class="pay-item-list">
<%
		for(CartItem item : productItems){
%>
									<li><%=item.getProd_name()%> (<%=item.getQty()%>개 / <%=df.format(item.getTotalPrice())%>원)</li>
<%
		}
%>
								</ul>
<%
	}
%>
							</td>
						</tr>
					</table>
				</div>

				<div class="rental-card">
					<h2>주문자 및 수령 정보</h2>
					<table class="detail-table">
						<tr><th>받는 분</th><td><%=receiver%></td></tr>
						<tr><th>연락처</th><td><%=phone%></td></tr>
						<tr><th>주소</th><td><%=address%></td></tr>
					</table>
				</div>

				<div class="rental-card pay-method-box">
					<h2>결제 수단 선택</h2>
					<label><input type="radio" name="pay_method" value="신용/체크카드" checked> 신용/체크카드</label>
					<label><input type="radio" name="pay_method" value="계좌이체"> 무통장입금 / 계좌이체</label>
					<label><input type="radio" name="pay_method" value="간편결제"> 간편결제</label>
				</div>
			</div>

			<div class="pay-right">
				<div class="rental-card">
					<h2>결제 금액 요약</h2>
					<div class="pay-summary-row">
						<span>주문 금액</span>
						<span><%=amountStr%>원</span>
					</div>
					<div class="pay-summary-row">
						<span>배송/출장 추가비</span>
						<span>0원</span>
					</div>
					<div class="pay-total-row">
						<span>최종 결제 금액</span>
						<strong><%=amountStr%>원</strong>
					</div>

					<div class="button-row">
						<input type="button" class="btn-outline" value="취소" onclick="location.href='<%=cancelUrl%>'">
						<input type="submit" class="rental-btn" value="결제하기">
					</div>
				</div>
			</div>
		</div>
	</form>
</div>

<%@ include file="/common/footer.jsp" %>
</body>
</html>