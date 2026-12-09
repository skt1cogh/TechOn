<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.CartItem"%>
<%@page import="java.util.Vector"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 장바구니 (견적서 저장, 주문하기) --%>
<%@include file="mypage_top.jsp"%>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	Vector<CartItem> clist = cart.getAllProducts();

	DecimalFormat df = new DecimalFormat("###,###");
	int partsTotal = 0;
	int optionTotal = 0;
%>
<script type="text/javascript">
	// 전체 비우기 확인
	function checkDelAll(){
		var answer = confirm('장바구니를 모두 비울까요?');
		if(answer){
			location.href = "cartDel.jsp?prod_num=all";
		}
	}

	// 견적서 저장 확인
	function saveCheck(){
		if(document.saveForm.est_title.value == ""){
			alert('견적서 제목을 입력하세요');
			document.saveForm.est_title.focus();
			return false;
		}
		return confirm('견적서를 저장할까요? 저장하면 장바구니는 비워집니다.');
	}
</script>

	<h2 class="page-title">장바구니</h2>
	<p class="page-desc">담은 상품을 확인하고 견적서로 저장하거나 바로 주문하세요.</p>

	<div class="card">
		<table class="cart-table">
			<tr>
				<th>번호</th>
				<th>분류</th>
				<th>상품명</th>
				<th>제조사</th>
				<th>단가</th>
				<th>수량</th>
				<th>금액</th>
				<th>삭제</th>
			</tr>
<%
	if(clist.size() == 0){
%>
			<tr>
				<td colspan="8">장바구니에 담은 상품이 없습니다.</td>
			</tr>
<%
	}else{
		for(CartItem item : clist){
%>
			<tr>
				<td><%=item.getProd_num() %></td>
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
				<td>
					<form method="post" action="cartEdit.jsp">
						<input type="text" name="qty" class="qty-input" value="<%=item.getQty() %>">
						<input type="hidden" name="prod_num" value="<%=item.getProd_num() %>">
						<input type="submit" value="수정" class="btn-outline">
					</form>
				</td>
				<td class="money"><b><%=df.format(item.getTotalPrice()) %>원</b></td>
				<td>
					<a href="cartDel.jsp?prod_num=<%=item.getProd_num() %>" class="link-delete">삭제</a>
				</td>
			</tr>
<%
			if(item.getCategory_code().equals("OPTION")){
				optionTotal += item.getTotalPrice();
			}else{
				partsTotal += item.getTotalPrice();
			}
		}
	}
%>
		</table>
	</div>

<%
	if(clist.size() > 0){
%>

	<!-- 합계 -->
	<div class="card total-box">
		<table width="100%">
			<tr>
				<td>부품 합계</td>
				<td align="right"><%=df.format(partsTotal) %>원</td>
			</tr>
			<tr>
				<td>조립 옵션 합계</td>
				<td align="right"><%=df.format(optionTotal) %>원</td>
			</tr>
			<tr>
				<td><b>총 견적 금액</b></td>
				<td align="right" class="total-price"><%=df.format(partsTotal + optionTotal) %>원</td>
			</tr>
		</table>
	</div>

	<div class="btn-area">
		<!-- 견적서 저장 / 주문하기 -->
		<input type="button" value="전체 비우기" class="btn-outline big" onclick="checkDelAll()">

		<form name="saveForm" method="post" action="estimateSavePro.jsp"
			style="display:inline" onsubmit="return saveCheck()">
			<input type="text" name="est_title" maxlength="30" placeholder="견적서 제목 (예: 게임용 PC 견적)">
			<input type="submit" value="견적서 저장" class="btn-outline big">
		</form>

		<a href="orderForm.jsp" class="btn-primary">주문하기</a>
	</div>
<%
	}
%>

	<div class="btn-area" style="text-align:left">
		<a href="<%=request.getContextPath() %>/product/product_main.jsp" class="btn-outline">← 상품 더 담으러 가기</a>
	</div>

<%@include file="mypage_bottom.jsp"%>
