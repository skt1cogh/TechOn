<%@page import="java.io.File"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null){
%>
	<script type="text/javascript">
		alert("로그인 후 이용 가능합니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}
	if(!mem_id.equals("admin")){
%>
	<script type="text/javascript">
		alert("관리자만 이용할 수 있습니다.");
		location.href="<%=request.getContextPath()%>/main.jsp";
	</script>
<%
		return;
	}
	RentalDao rdao = RentalDao.getInstance();

	ArrayList<RentalBean> plists = rdao.productAll();
	DecimalFormat df = new DecimalFormat("###,###");

	String[] category = {"NOTEBOOK", "DESKTOP", "MONITOR", "MOBILE", "APPLIANCE"};
	String[] categoryName = {"노트북", "데스크톱", "모니터", "모바일", "가전 제품"};
	String imgDir = config.getServletContext().getRealPath("/images/rental");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 상품 관리</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/rental/rental_admin.css">
</head>
<body>
	<table class="rental-admin-header" cellspacing="0">
		<tr>
			<td width="25%"><img src="<%=request.getContextPath()%>/images/techon_white.png" alt="TechOn"></td>
			<td width="50%" align="center" class="admin-title">대여 관리</td>
			<td width="25%" align="right"><a href="<%=request.getContextPath()%>/admin/admin_main.jsp">관리자 메인</a></td>
		</tr>
	</table>

	<div class="rental-container">
		<div class="sub-tab">
			<a href="rentalList.jsp">대여 신청 관리</a>
			<a class="on" href="rentalProductList.jsp">대여 상품 · 요금 관리</a>
		</div>

		<h1>대여 상품 관리</h1>
		<p class="page-desc">대여 상품과 일일 요금을 관리하세요.</p>

		<div class="rental-card">
			<h2>등록된 대여 상품</h2>
			<p class="section-desc">총 <%=plists.size()%>개 · 모델명을 누르면 수정할 수 있습니다.</p>
			<table class="rental-list-table">
				<tr>
					<th>번호</th>
					<th>사진</th>
					<th>분류</th>
					<th>모델명</th>
					<th>일일 요금</th>
				</tr>
			<%
				if(plists.size() == 0){
					out.println("<tr><td colspan=5>등록된 대여 상품이 없습니다.</td></tr>");
				}else{
					for(RentalBean pb : plists){
						String cname = pb.getCategory_code();
						for(int i=0; i<category.length; i++){
							if(category[i].equals(pb.getCategory_code())){
								cname = categoryName[i];
							}
						}
						File imgFile = new File(imgDir, "rental_" + pb.getRental_prod_num() + ".jpg");
			%>
				<tr>
					<td><%=pb.getRental_prod_num()%></td>
					<td>
					<%
						if(imgFile.exists()){
					%>
						<img src="<%=request.getContextPath()%>/images/rental/rental_<%=pb.getRental_prod_num()%>.jpg" width="40" height="40">
					<%
						}else{
							out.print("-");
						}
					%>
					</td>
					<td><%=cname%></td>
					<td><a class="model-link" href="rentalProductForm.jsp?rental_prod_num=<%=pb.getRental_prod_num()%>"><%=pb.getModel_name()%></a></td>
					<td><%=df.format(pb.getDay_price())%>원/일</td>
				</tr>
			<%
					}//for
				}//else
			%>
			</table>
			<div class="button-row">
				<a class="rental-btn" href="rentalProductForm.jsp">새 상품 등록</a>
			</div>
		</div>
	</div>

	<%@ include file="/common/footer.jsp" %>
</body>
</html>
