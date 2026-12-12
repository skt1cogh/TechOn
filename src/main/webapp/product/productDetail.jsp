<%@page import="java.text.DecimalFormat"%>
<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=19">

<%
	int prod_num = Integer.parseInt(request.getParameter("prod_num"));

	ProductDao pdao = ProductDao.getInstance();
	ProductBean pb = pdao.selectByNum(prod_num);

	DecimalFormat df = new DecimalFormat("#,###");

	// [파트 3] 숨김 상품은 목록에 안 보이게
	String prodStat = pb.getProd_stat();
	if(prodStat == null){
		prodStat = "판매중";
	}
%>

<%@ include file="/common/header.jsp" %>

<div class="detail-top">
	<a href="javascript:history.back()" class="detail-back">← 목록보기</a>
</div>

<div class="detail-wrap">
<table class="detail-layout">
	<tr>
		<td class="detail-img">
			<img alt="<%=pb.getProd_name()%>" src="<%=request.getContextPath()%>/images/<%=pb.getProd_img()%>">
		</td>
		<td class="detail-info">
			<table class="detail-table">
				<tr>
					<th>상품 카테고리</th>
					<td><span class="detail-badge"><%=pb.getCategory_code()%></span></td>
				</tr>
				<tr>
					<th>상품명</th>
					<td class="detail-name"><%=pb.getProd_name()%></td>
				</tr>
				<tr>
					<th>가격</th>
					<td class="detail-price"><%=df.format(pb.getPrice())%><span>원</span></td>
				</tr>
				<tr>
					<th>스펙</th>
					<td class="detail-spec">
					<%
						String spec = pb.getSpec_detail() == null ? "" : pb.getSpec_detail();
						for(String item : spec.split("\\|")){
							item = item.trim();
							if(item.isEmpty()) continue;
							String[] kv = item.split(":", 2);
					%>
						<div><span><%= kv.length == 2 ? kv[0].trim() : "" %></span><%= kv.length == 2 ? kv[1].trim() : item %></div>
					<% } %>
					</td>
				</tr>
				<tr>
					<th>구매</th>
					<td>
					<%-- [파트 3] 판매중이고 재고 있을 때만 장바구니/구매 버튼 --%>
					<% if(prodStat.equals("판매중") && pb.getStock() > 0){ %>
						<div class="detail-actions">
							<%-- [파트 3] 수량 하나로 장바구니 담기 / 바로 구매 (누른 버튼에 따라 동작) --%>
							<form method="post" action="cartAddMain.jsp" class="detail-cart-form" style="display:flex; align-items:center; gap:10px; flex:1; margin:0;">
								<input type="number" name="qty" value="1" min="1" max="<%=pb.getStock()%>" class="detail-qty">
								<input type="hidden" name="prod_num" value="<%=pb.getProd_num()%>">
								<button type="submit" class="btn-cart" title="장바구니 담기" aria-label="장바구니 담기"></button>
								<button type="submit" name="buy" value="yes" class="btn-buy" style="flex:1;">구매</button>
							</form>
						</div>
						<p class="detail-stock">재고 <%=pb.getStock()%>개</p>
					<% }else if(prodStat.equals("판매중")){ %>
						<span class="detail-soldout">품절</span>
					<% }else{ %>
						<span class="detail-soldout"><%=prodStat %></span>
					<% } %>
					</td>
				</tr>
			</table>
		</td>
	</tr>
</table>
</div>

<%-- [파트 3] 상세 화면에서 장바구니 담기 : 화면 이동 없이 알림만 --%>
<style>
	.cart-toast{
		display:none;position:fixed;left:50%;bottom:40px;transform:translateX(-50%);z-index:2000;
		background:#111827;color:#fff;font-size:14px;font-weight:700;padding:12px 22px;border-radius:999px;
		box-shadow:0 8px 24px rgb(0 0 0/.2);
	}
</style>
<div class="cart-toast" id="cartToast"></div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
$(document).ready(function(){

	var ctx = "<%=request.getContextPath()%>";

	// 장바구니 담기 버튼 (페이지 이동 없이)
	$(".btn-cart").click(function(){
		var f = $(this).closest("form");

		$.ajax({
			url : ctx + "/product/cartAddAjax.jsp",
			type : "post",
			data : {prod_num : f.find("input[name=prod_num]").val(),
					qty : f.find("input[name=qty]").val()},
			success : function(result){
				result = $.trim(result);
				if(result == "OK"){
					$("#cartToast").text("장바구니에 담았어요").stop(true, true).fadeIn(150).delay(1200).fadeOut(300);
					refreshCount();
				}else{
					alert(result);
				}
			}
		});
		return false;
	});

	// 헤더 가방 아이콘 숫자 바꾸기
	function refreshCount(){
		$.ajax({
			url : ctx + "/estimate/cartAside.jsp",
			data : {box : "yes"},
			cache : false,
			success : function(result){
				var count = $("<div>").html(result).find("#cartCount").text();
				if($(".btn-bag .bag-count").length == 0){
					$(".btn-bag").append("<span class='bag-count'></span>");
				}
				$(".btn-bag .bag-count").text(count);
			}
		});
	}

}); // document ready
</script>

<%@ include file="/common/footer.jsp" %>