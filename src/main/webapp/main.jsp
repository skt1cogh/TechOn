<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- TechOn 메인 화면: 견적 / 수리 / 대여 중 하나를 골라 시작 --%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn</title>
<link rel="stylesheet" href="<%=request.getContextPath() %>/style.css">
<style>
	/* 푸터를 항상 화면 맨 아래에 붙이기 */
	body { display: flex; flex-direction: column; min-height: 100vh; }
	.container { flex: 1; width: 100%; }

	/* 제목 */
	.main-title { text-align: center; margin: 30px 0 40px; }
	.main-title h2 { font-size: 34px; font-weight: 800; letter-spacing: -1px; }
	.main-title p { color: #6c757d; font-size: 15px; margin-top: 6px; }

	/* 카드 3개를 가로로 나란히 */
	.service-list { display: flex; gap: 28px; }

	.service-card {
		flex: 1;                           /* 3개가 같은 너비 */
		background-color: var(--bg-light);
		border: 1px solid var(--border-light);
		border-radius: 16px;
		overflow: hidden;                  /* 사진 모서리도 둥글게 잘림 */
		transition: 0.2s;
	}
	.service-card:hover {
		transform: translateY(-6px);       /* 마우스 올리면 살짝 떠오름 */
		box-shadow: 0 12px 28px rgba(0, 0, 0, 0.12);
	}

	/* 사진: 크기가 달라도 같은 크기로 보이게 (넘치는 부분은 잘라냄) */
	.service-img {
		width: 100%;
		height: 220px;
		object-fit: cover;
		display: block;
	}

	.service-body { padding: 26px 28px 30px; }
	.service-num { color: var(--primary-blue); font-size: 13px; font-weight: 800; }
	.service-name { font-size: 28px; font-weight: 800; margin: 2px 0 10px; }
	.service-desc { color: #6c757d; font-size: 15px; line-height: 1.6; height: 50px; }

	.service-btn { margin-top: 24px; }
</style>
</head>
<body>

<!-- 팀 공통 헤더 -->
<%@include file="/common/header.jsp"%>

<div class="container">

	<div class="main-title">
		<h2>무엇을 도와드릴까요?</h2>
		<p>견적, 수리, 대여 중 하나를 골라 시작하세요.</p>
	</div>

	<div class="service-list">

		<!-- 01 견적 -->
		<div class="service-card">
			<img src="<%=request.getContextPath() %>/images/main_estimate.jpg" class="service-img" alt="PC 견적">
			<div class="service-body">
				<div class="service-num">01</div>
				<div class="service-name">견적</div>
				<p class="service-desc">부품을 골라 장바구니에 담고<br>조립 옵션까지 넣어 견적서를 만들어요</p>
				<a href="<%=request.getContextPath() %>/estimate/estimateMain.jsp" class="btn-primary service-btn">견적 짜러 가기 →</a>
			</div>
		</div>

		<!-- 02 수리 -->
		<div class="service-card">
			<img src="<%=request.getContextPath() %>/images/main_repair.jpg" class="service-img" alt="수리">
			<div class="service-body">
				<div class="service-num">02</div>
				<div class="service-name">수리</div>
				<p class="service-desc">고장 난 PC·노트북·가전을 접수하고<br>진단과 수리 진행 상황을 확인해요</p>
				<a href="<%=request.getContextPath() %>/repair/repair_main.jsp" class="btn-primary service-btn">수리 신청하러 가기 →</a>
			</div> 
		</div>

		<!-- 03 대여 -->
		<div class="service-card">
			<img src="<%=request.getContextPath() %>/images/main_rental.jpg" class="service-img" alt="대여">
			<div class="service-body">
				<div class="service-num">03</div>
				<div class="service-name">대여</div>
				<p class="service-desc">고사양 PC·노트북·모니터를<br>필요한 기간만큼 빌려 써요</p>
				<a href="<%=request.getContextPath() %>/rental/rental_main.jsp" class="btn-primary service-btn">대여 상품 보러 가기 →</a>
			</div>
		</div>

	</div>
</div>

<!-- 팀 공통 푸터 -->
<%@include file="/common/footer.jsp"%>

</body>
</html>
