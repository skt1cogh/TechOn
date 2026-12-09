<%@page import="java.io.File"%>
<%@page import="rental.RentalDao"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String mem_id = (String)session.getAttribute("mem_id");
	if(mem_id == null || !mem_id.equals("admin")){
%>
	<script type="text/javascript">
		alert("관리자만 이용할 수 있습니다.");
		location.href="<%=request.getContextPath()%>/member/login.jsp";
	</script>
<%
		return;
	}

	String configFd = config.getServletContext().getRealPath("/images/rental");
	File dir = new File(configFd);
	if(!dir.exists()){
		dir.mkdir();
	}
	System.out.println("configFd:" + configFd);

	int maxSize = 1024 * 1024 * 5;
	String encoding = "UTF-8";
	MultipartRequest multi = null;

	multi = new MultipartRequest(request, configFd, maxSize, encoding, new DefaultFileRenamePolicy());

	RentalDao rdao = RentalDao.getInstance();
	int rental_prod_num = rdao.getNextProdNum();
	int cnt = rdao.insertProduct(rental_prod_num, multi);

	String msg, url;
	if(cnt > 0){
		msg = "대여 상품이 등록되었습니다.";
		url = "rental_item_list.jsp";
	}else{
		String rental_img = multi.getFilesystemName("rental_img");
		if(rental_img != null){
			File delFile = new File(configFd, rental_img);
			delFile.delete();	
		}
		msg = "대여 상품 등록에 실패했습니다.";
		url = "rental_insert.jsp";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
<<<<<<< HEAD
</script>
=======
</script>
>>>>>>> branch 'public' of https://github.com/skt1cogh/TechOn.git
