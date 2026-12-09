<%@page import="product.ProductDao"%>
<%@page import="product.ProductBean"%>
<%@page import="estimate.EstimateItemBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.CartItem"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 견적서 상품을 장바구니에 다시 담기 --%>
estimateDetail.jsp(est_num) => estimateToCart.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	int est_num = Integer.parseInt(request.getParameter("est_num"));

	EstimateDao edao = EstimateDao.getInstance();
	ArrayList<EstimateItemBean> items = edao.getEstimateDetail(est_num);

	ProductDao pdao = ProductDao.getInstance();

	int addCount = 0;
	String failName = "";

	for(EstimateItemBean ib : items){
		String prod_num = ib.getProd_num() + "";
		String qty = ib.getQty() + "";

		ProductBean pb = pdao.selectByNum(ib.getProd_num());
		int already = 0;
		for(CartItem item : cart.getAllProducts()){
			if(item.getProd_num() == ib.getProd_num()){
				already = item.getQty();
			}
		}

		// 없는 상품, 판매중이 아닌 상품, 재고 부족이면 못 담음
		if(pb == null || (pb.getProd_stat() != null && !pb.getProd_stat().equals("판매중"))
				|| pb.getStock() < already + ib.getQty()){
			failName += ib.getProd_name() + " ";
		}else{
			cart.addProduct(prod_num, qty);
			addCount++;
		}
	}

	String msg = addCount + "개 품목을 장바구니에 담았습니다. (가격은 현재 가격으로 바뀝니다)";
	if(!failName.equals("")){
		msg += "\\n판매 중지 또는 재고 부족으로 못 담은 상품: " + failName;
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href = "cartList.jsp";
</script>
