<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.CartItem"%>
<%@page import="java.util.Vector"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	Vector<CartItem> clist = cart.getAllProducts();

	DecimalFormat df = new DecimalFormat("###,###");
	int partsTotal = 0;   // 부품 합계
	int optionTotal = 0;  // 조립 옵션 합계
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>장바구니 - TechOn</title>
<link rel="stylesheet" href="<%=request.getContextPath() %>/style.css">
<style>
	.page-title { font-size: 26px; font-weight: 800; }
	.page-desc { color: var(--text-muted); margin-bottom: 24px; }

	.cart-table { width: 100%; border-collapse: collapse; }
	.cart-table th { padding: 12px 10px; font-size: 14px; border-bottom: 2px solid var(--text-dark); }
	.cart-table td { padding: 14px 10px; text-align: center; border-bottom: 1px solid var(--border-light); }
	.cart-table .name { text-align: left; font-weight: 600; }
	.cart-table .money { text-align: right; }

	.badge { padding: 2px 10px; border-radius: 20px; font-size: 12px; font-weight: 700;
		background-color: #e9f6fe; color: var(--primary-blue); }
	.badge-option { padding: 2px 10px; border-radius: 20px; font-size: 12px; font-weight: 700;
		background-color: #f1f3f5; color: #495057; }

	.qty-input { width: 50px; padding: 4px; text-align: center;
		border: 1px solid var(--border-light); border-radius: 6px; }
	.btn-outline { padding: 5px 12px; background: white; border: 1px solid var(--border-light);
		border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; }
	.btn-outline:hover { border-color: var(--primary-blue); color: var(--primary-blue); }
	.link-delete { color: var(--text-muted); font-size: 13px; }

	.total-box { width: 360px; margin: 24px 0 0 auto; }
	.total-box td { padding: 6px 0; }
	.total-price { font-size: 24px; font-weight: 800; color: var(--primary-blue); }

	.save-box { margin-top: 24px; text-align: right; }
	.save-box input[type=text] { width: 280px; padding: 9px 12px;
		border: 1px solid var(--border-light); border-radius: 6px; }

	.test-links { margin-top: 30px; font-size: 14px; }
	.test-links a { color: var(--primary-blue); }
</style>
<script type="text/javascript">
	// 전체 비우기 (Minimall prod_list.jsp의 checkDel과 같은 방법)
	function checkDelAll(){
		var answer = confirm('장바구니를 모두 비울까요?');
		if(answer){
			location.href = "cartDel.jsp?prod_num=all";
		}
	}

	// 견적서 저장 전 확인 (Minimall writeSave와 같은 방법)
	function saveCheck(){
		if(document.saveForm.est_title.value == ""){
			alert('견적서 제목을 입력하세요');
			document.saveForm.est_title.focus();
			return false;
		}
		return confirm('견적서를 저장할까요? 저장하면 장바구니는 비워집니다.');
	}
</script>
</head>
<body>

<%-- 임시 헤더: 파트 1의 header.jsp가 완성되면 이 부분을 include로 바꾸기 --%>
<div class="header-light">
	<a href="<%=request.getContextPath() %>/" class="logo-wrap">
		<span class="logo-icon"><span class="logo-icon-t">T</span></span>
		<span><span class="logo-text-tech">Tech</span><span class="logo-text-on">On</span></span>
	</a>
	<div class="nav-menu">
		<a href="#">견적</a>
		<a href="#">수리</a>
		<a href="#">대여</a>
		<a href="#">커뮤니티</a>
		<a href="cartList.jsp" class="active">장바구니(<%=clist.size() %>)</a>
	</div>
	<a href="#" class="btn-login">로그인</a>
</div>

<div class="container">
	<h2 class="page-title">장바구니</h2>
	<p class="page-desc">담은 부품과 조립 옵션을 확인하고 견적서로 저장하세요.</p>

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
						<span class="badge"><%=item.getCategory_code() %></span>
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
			// 합계 계산 (옵션과 부품을 나눠서 더하기)
			if(item.getCategory_code().equals("OPTION")){
				optionTotal += item.getTotalPrice();
			}else{
				partsTotal += item.getTotalPrice();
			}
		}//for
	}//else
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

	<!-- 견적서 저장 -->
	<div class="save-box">
		<input type="button" value="전체 비우기" class="btn-outline" onclick="checkDelAll()">
		<form name="saveForm" method="post" action="estimateSavePro.jsp"
			style="display:inline" onsubmit="return saveCheck()">
			<input type="text" name="est_title" maxlength="30" placeholder="견적서 제목 (예: 게임용 PC 견적)">
			<input type="submit" value="견적서 저장" class="btn-primary">
		</form>
	</div>
<%
	}//if
%>

	<!-- ===== 테스트용 링크: 상품 페이지(파트 2)가 생기면 지우기 ===== -->
	<div class="test-links">
		<b>[테스트용] 담아 보기</b> :
		<a href="cartAdd.jsp?prod_num=1&qty=1">CPU</a> |
		<a href="cartAdd.jsp?prod_num=2&qty=2">메모리 2개</a> |
		<a href="cartAdd.jsp?prod_num=3&qty=1">그래픽카드</a> |
		<a href="cartAdd.jsp?prod_num=4&qty=1">일반 조립비</a> |
		<a href="cartAdd.jsp?prod_num=5&qty=1">OS 설치비</a>
	</div>
</div>

</body>
</html>
