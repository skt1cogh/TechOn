<%@page import="java.text.DecimalFormat"%>
<%@page import="estimate.CartItem"%>
<%@page import="estimate.CartBean"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 상품 메인 오른쪽 장바구니 칸 --%>
<%
	CartBean asideCart = (CartBean)session.getAttribute("cart");

	int asideCount = 0;
	int asideTotal = 0;
	if(asideCart != null){
		asideCount = asideCart.getAllProducts().size();
		for(CartItem item : asideCart.getAllProducts()){
			asideTotal += item.getTotalPrice();
		}
	}

	DecimalFormat asideDf = new DecimalFormat("###,###");
	String asideCtx = request.getContextPath();

	// box=yes 로 부르면 장바구니 칸만 다시 그려줌 (새로고침 없이 바꿀 때)
	boolean onlyBox = "yes".equals(request.getParameter("box"));

	if(!onlyBox){
%>
<style>
	.em-cart-list .ca-left{display:flex;flex-direction:column;gap:6px}
	.em-cart-list .ca-right{display:flex;flex-direction:column;align-items:flex-end;gap:6px}
	.em-cart-list .ca-qty{display:flex;align-items:center;gap:8px}
	.em-cart-list .ca-qty a{
		width:24px;height:24px;line-height:22px;text-align:center;
		border:1px solid #e5e7eb;border-radius:6px;font-weight:700;color:#111827;
	}
	.em-cart-list .ca-qty a:hover{border-color:#3b82f6;color:#3b82f6}
	.em-cart-list .ca-qty b{min-width:16px;text-align:center}
	.em-cart-list .ca-del{font-size:12px;color:#9ca3af}
	.em-cart-list .ca-del:hover{color:#ef4444}
	.cart-toast{
		display:none;position:fixed;left:50%;bottom:40px;transform:translateX(-50%);z-index:2000;
		background:#111827;color:#fff;font-size:14px;font-weight:700;padding:12px 22px;border-radius:999px;
		box-shadow:0 8px 24px rgb(0 0 0/.2);
	}
</style>
<div class="cart-toast" id="cartToast"></div>
<div id="cartAsideBox">
<%
	}
%>
<aside class="em-card em-cart">
	<h2 class="em-title">장바구니 <span id="cartCount"><%=asideCount %></span></h2>

<%
	if(asideCount == 0){
%>
	<div class="em-cart-empty" id="cartEmpty">담은 상품이 없어요</div>
<%
	}else{
%>
	<ul class="em-cart-list" id="cartList">
	<%
		for(CartItem item : asideCart.getAllProducts()){
	%>
		<li>
			<div class="ca-left">
				<span><%=item.getProd_name() %></span>
			<%
				// 조립 옵션은 장바구니 화면에서만 고르므로 수량 / 삭제 버튼 없음
				if(item.getCategory_code().equals("OPTION")){
			%>
				<span class="n">조립 옵션</span>
			<%
				}else{
			%>
				<div class="ca-qty">
					<a href="<%=asideCtx %>/product/cartEditMain.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() - 1 %>">-</a>
					<b><%=item.getQty() %></b>
					<a href="<%=asideCtx %>/product/cartEditMain.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() + 1 %>">+</a>
				</div>
			<%
				}
			%>
			</div>
			<div class="ca-right">
				<span class="p"><%=asideDf.format(item.getTotalPrice()) %>원</span>
			<% if(!item.getCategory_code().equals("OPTION")){ %>
				<a href="<%=asideCtx %>/product/cartDelMain.jsp?prod_num=<%=item.getProd_num() %>" class="ca-del">삭제</a>
			<% } %>
			</div>
		</li>
	<%
		}
	%>
	</ul>
<%
	}
%>

	<div class="em-cart-total"><span>합계</span><b id="cartTotal"><%=asideDf.format(asideTotal) %>원</b></div>

	<a href="<%=asideCtx %>/estimate/cartList.jsp" class="em-cart-btn">견적서 만들기</a>
	<a href="<%=asideCtx %>/estimate/cartList.jsp" class="em-cart-btn ghost">장바구니 보기</a>
</aside>
<%
	if(!onlyBox){
%>
</div>

<script type="text/javascript">
if(window.jQuery){
$(document).ready(function(){

	var ctx = "<%=asideCtx %>";

	// 잠깐 떴다가 사라지는 알림
	function showToast(msg){
		$("#cartToast").text(msg).stop(true, true).fadeIn(150).delay(1200).fadeOut(300);
	}

	// 장바구니 칸 + 헤더 개수 다시 그리기
	function refreshCart(){
		$.ajax({
			url : ctx + "/estimate/cartAside.jsp",
			data : {box : "yes"},
			cache : false,
			success : function(result){
				$("#cartAsideBox").html(result);

				var count = $("#cartCount").text();
				if($(".btn-bag .bag-count").length == 0){
					$(".btn-bag").append("<span class='bag-count'></span>");
				}
				$(".btn-bag .bag-count").text(count);
				if(count == "0"){
					$(".btn-bag .bag-count").remove();
				}
			}
		});
	}

	// 장바구니 담기 버튼 (페이지 이동 없이)
	$(document).on("click", ".btn-cart", function(){
		var f = $(this).closest("form");

		$.ajax({
			url : ctx + "/product/cartAddAjax.jsp",
			type : "post",
			data : {prod_num : f.find("input[name=prod_num]").val(),
					qty : f.find("input[name=qty]").val()},
			success : function(result){
				result = $.trim(result);
				if(result == "OK"){
					refreshCart();
					showToast("장바구니에 담았어요");
				}else{
					alert(result);
				}
			}
		});
		return false;
	});

	// 장바구니 칸의 + / - / 삭제 (페이지 이동 없이)
	$(document).on("click", "#cartAsideBox .ca-qty a, #cartAsideBox .ca-del", function(){
		var url = $(this).attr("href").replace("Main.jsp", "Ajax.jsp");

		$.ajax({
			url : url,
			cache : false,
			success : function(result){
				result = $.trim(result);
				if(result == "OK"){
					refreshCart();
				}else{
					alert(result);
				}
			}
		});
		return false;
	});

}); // document ready
}
</script>
<%
	}
%>
