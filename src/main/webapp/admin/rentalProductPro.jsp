<%@page import="java.io.File"%>
<%@page import="rental.RentalDao"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
rentalProductForm.jsp => rentalProductPro.jsp<br>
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

	String uploadDir = config.getServletContext().getRealPath("/images/rental");
	File dir = new File(uploadDir);
	if(!dir.exists()){
		dir.mkdir();
	}
	System.out.println("uploadDir : " + uploadDir);
	int maxSize = 1024*1024*10;

	MultipartRequest mr = new MultipartRequest(request, uploadDir, maxSize, "UTF-8", new DefaultFileRenamePolicy());

	int rental_prod_num = Integer.parseInt(mr.getParameter("rental_prod_num"));
	String newImage = mr.getFilesystemName("rental_img");

	int cnt;
	if(rental_prod_num == 0){
		rental_prod_num = rdao.getNextProdNum();
		cnt = rdao.insertProduct(rental_prod_num, mr);
	}else{
		cnt = rdao.updateProduct(mr);
	}

	if(newImage != null){
		File upFile = new File(uploadDir, newImage);
		File saveFile = new File(uploadDir, "rental_" + rental_prod_num + ".jpg");
		if(cnt > 0){
			if(saveFile.exists()){
				saveFile.delete();
			}
			upFile.renameTo(saveFile);
		}else{
			upFile.delete();
		}
	}

	String msg, url;
	if(cnt > 0){
		msg = "상품 정보가 저장되었습니다.";
		url = "rentalProductList.jsp";
	}else{
		msg = "상품 정보 저장에 실패했습니다.";
		url = "rentalProductForm.jsp";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>
