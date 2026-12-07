<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%--
	견적 파트 공통 위쪽 (Minimall의 mall_top.jsp 역할)
	각 페이지 맨 위에서 estimate_top.jsp를 include 해서 사용
	팀 공통 헤더(common/header.jsp)를 여기서 불러옴
--%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 견적</title>
<link rel="stylesheet" href="<%=request.getContextPath() %>/style.css">
<style>
	/* 푸터를 항상 화면 맨 아래에 붙이기
	   내용이 짧아도 가운데(container)가 남는 공간을 채워서 푸터가 아래로 밀려남 */
	body { display: flex; flex-direction: column; min-height: 100vh; }
	.container { flex: 1; width: 100%; }

	.page-title { font-size: 26px; font-weight: 800; }
	.page-desc { color: var(--text-muted); margin-bottom: 24px; }

	/* 장바구니 / 내 견적서 탭 */
	.sub-tab { margin-bottom: 24px; border-bottom: 1px solid var(--border-light); }
	.sub-tab a { display: inline-block; padding: 10px 18px; font-weight: 700; color: #6c757d;
		border-bottom: 2px solid transparent; margin-bottom: -1px; }
	.sub-tab a.on { color: #3b82f6; border-bottom: 2px solid #3b82f6; }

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
	.btn-outline { display: inline-block; padding: 5px 12px; background: white; border: 1px solid var(--border-light);
		border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; }
	.btn-outline:hover { border-color: var(--primary-blue); color: var(--primary-blue); }
	.link-delete { color: var(--text-muted); font-size: 13px; }
	.link-title { color: var(--text-dark); font-weight: 700; }
	.link-title:hover { color: var(--primary-blue); }

	.total-box { width: 360px; margin: 24px 0 0 auto; }
	.total-box td { padding: 6px 0; }
	.total-price { font-size: 24px; font-weight: 800; color: var(--primary-blue); }

	.btn-area { margin-top: 24px; text-align: right; }
	.btn-area input[type=text] { width: 280px; padding: 9px 12px;
		border: 1px solid var(--border-light); border-radius: 6px; }

	.test-links { margin-top: 30px; font-size: 14px; }
	.test-links a { color: var(--primary-blue); }
</style>
</head>
<body>

<!-- 팀 공통 헤더 (견적 메뉴에 밑줄이 자동으로 들어감) -->
<%@include file="/common/header.jsp"%>

<div class="container">

	<!-- 견적 짜기 / 장바구니 / 내 견적서 탭 (지금 보고 있는 페이지에 파란 밑줄) -->
	<div class="sub-tab">
		<a href="<%=request.getContextPath() %>/estimate/estimateMain.jsp"
		   class="<%= request.getRequestURI().contains("estimateMain") ? "on" : "" %>">견적 짜기</a>
		<a href="<%=request.getContextPath() %>/estimate/cartList.jsp"
		   class="<%= request.getRequestURI().contains("cart") ? "on" : "" %>">장바구니</a>
		<a href="<%=request.getContextPath() %>/estimate/estimateList.jsp"
		   class="<%= request.getRequestURI().contains("estimateList") || request.getRequestURI().contains("estimateDetail") ? "on" : "" %>">내 견적서</a>
	</div>
