<%@page import="estimate.OrderBean"%>
<%@page import="estimate.OrderDao"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.CartItem"%>
<%@page import="java.util.Vector"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 주문서 작성 --%>
<%@include file="mypage_top.jsp"%>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	Vector<CartItem> clist = cart.getAllProducts();

	if(clist.size() == 0){
%>
		<script type="text/javascript">
			alert('장바구니가 비어 있습니다.');
			location.href = "cartList.jsp";
		</script>
<%
		return;
	}

	// 로그인 확인
	if(session.getAttribute("mem_num") == null){
%>
		<script type="text/javascript">
			alert('로그인이 필요합니다.');
			location.href = "<%=request.getContextPath()%>/member/login.jsp";
		</script>
<%
		return;
	}
	int mem_num = (Integer)session.getAttribute("mem_num");

	OrderDao odao = OrderDao.getInstance();
	OrderBean member = odao.getMemberInfo(mem_num);
	String receiver = member.getReceiver() == null ? "" : member.getReceiver();
	String phone = member.getPhone() == null ? "" : member.getPhone();
	String address = member.getAddress() == null ? "" : member.getAddress();

	DecimalFormat df = new DecimalFormat("###,###");
	int total = 0;
%>
<style>
	.order-form td { padding: 10px 6px; }
	.order-form .label { width: 110px; font-weight: 700; color: #495057; }
	.order-form input[type=text] { width: 100%; padding: 9px 12px; border: 1px solid var(--border-light); border-radius: 6px; }
	.section-title { font-size: 18px; margin: 28px 0 12px; }
</style>
<script type="text/javascript">
	// 주문서 입력 확인
	function orderCheck(){
		if(document.orderForm.receiver.value == ""){
			alert('받는 분을 입력하세요');
			document.orderForm.receiver.focus();
			return false;
		}
		if(document.orderForm.phone.value == ""){
			alert('연락처를 입력하세요');
			document.orderForm.phone.focus();
			return false;
		}
		if(document.orderForm.address.value == ""){
			alert('배송 주소를 입력하세요');
			document.orderForm.address.focus();
			return false;
		}
		return true;
	}
</script>

	<h2 class="page-title">주문서 작성</h2>
	<p class="page-desc">주문 상품과 배송 정보를 확인하고 결제해 주세요.</p>

	<h3 class="section-title">주문 상품</h3>
	<!-- 주문 상품 -->
	<div class="card">
		<table class="cart-table">
			<tr>
				<th>분류</th>
				<th>상품명</th>
				<th>제조사</th>
				<th>단가</th>
				<th>수량</th>
				<th>금액</th>
			</tr>
<%
	for(CartItem item : clist){
		total += item.getTotalPrice();
%>
			<tr>
				<td>
				<%
					if(item.getCategory_code().equals("OPTION")){
				%>
						<span class="badge-option">조립옵션</span>
				<%
					}else{
				%>
						<span class="badge"><%=item.getCategory_code().toUpperCase() %></span>
				<%
					}
				%>
				</td>
				<td class="name"><%=item.getProd_name() %></td>
				<td><%=item.getCompany() %></td>
				<td class="money"><%=df.format(item.getPrice()) %>원</td>
				<td><%=item.getQty() %></td>
				<td class="money"><b><%=df.format(item.getTotalPrice()) %>원</b></td>
			</tr>
<%
	}
%>
		</table>
	</div>

	<form name="orderForm" method="post" action="<%=request.getContextPath()%>/common/payForm.jsp?type=product" onsubmit="return orderCheck()">

		<!-- 배송 정보 -->
		<h3 class="section-title">배송 정보</h3>
		<div class="card">
			<table class="order-form" width="100%">
				<tr>
					<td class="label">받는 분</td>
					<td><input type="text" name="receiver" maxlength="10" value="<%=receiver %>"></td>
				</tr>
				<tr>
					<td class="label">연락처</td>
					<td><input type="text" name="phone" maxlength="20" value="<%=phone %>" placeholder="010-0000-0000"></td>
				</tr>
				<tr>
					<td class="label">배송 주소</td>
					<td><input type="text" name="address" maxlength="60" value="<%=address %>"></td>
				</tr>
			</table>
		</div>

		<!-- 결제 금액 -->
		<div class="card total-box">
			<table width="100%">
				<tr>
					<td><b>총 결제 금액</b></td>
					<td align="right" class="total-price"><%=df.format(total) %>원</td>
				</tr>
			</table>
		</div>

		<div class="btn-area">
			<a href="cartList.jsp" class="btn-outline big">장바구니로 돌아가기</a>
			<input type="submit" value="결제하기" class="btn-primary">
		</div>
	</form>

<%@include file="mypage_bottom.jsp"%>
