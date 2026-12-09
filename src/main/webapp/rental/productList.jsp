<%@page import="java.io.File"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};

	String[] price = {"1", "2", "3"};
	String[] priceName = {"1만원 미만", "1만원 ~ 2만원", "2만원 이상"};

	String[] cates = request.getParameterValues("category");
	String[] prices = request.getParameterValues("price");
	String keyword = request.getParameter("keyword");
	String sort = request.getParameter("sort");
	if(keyword == null){
		keyword = "";
	}
	if(sort == null){
		sort = "";
	}

	RentalDao rdao = RentalDao.getInstance();
	ArrayList<RentalBean> plists = rdao.productSearch(cates, prices, keyword, sort);

	String imgDir = config.getServletContext().getRealPath("/images/rental");
	DecimalFormat df = new DecimalFormat"###,###";
	
	String selCate = "";	
	String selCateName = "";
	String filterTitle = "대여 상품 세부조건";
	if(cates != null && cates.length == 1){
	selCate = cates[0];
	for(int i = 0; i <category.length; i++){
		if(category[i].equals(selCate)
				)
	}