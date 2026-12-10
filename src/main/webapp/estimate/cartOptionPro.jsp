<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductBean"%>
<%@page import="estimate.EstimateDao"%>
<%@page import="estimate.CartItem"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 조립 옵션 적용 (체크한 옵션은 담고, 체크 푼 옵션은 빼기) --%>
cartList.jsp(option) => cartOptionPro.jsp<br>

<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	// 체크한 옵션 번호들
	String[] checked = request.getParameterValues("option");

	ArrayList<ProductBean> options = EstimateDao.getInstance().getOptions();

	for(ProductBean op : options){
		String num = op.getProd_num() + "";

		// 체크했는지
		boolean want = false;
		if(checked != null){
			for(int i = 0; i < checked.length; i++){
				if(checked[i].equals(num)){
					want = true;
				}
			}
		}

		// 이미 장바구니에 있는지
		boolean have = false;
		for(CartItem item : cart.getAllProducts()){
			if(item.getProd_num() == op.getProd_num()){
				have = true;
			}
		}

		if(want && !have){
			cart.addProduct(num, "1");
		}else if(!want && have){
			cart.removeProduct(num);
		}
	}

	response.sendRedirect("cartList.jsp");
%>
