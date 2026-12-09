<%@page import="product.ProductDao"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<jsp:useBean id="pb" class="product.ProductBean"/>

<% 
	request.setCharacterEncoding("UTF-8");

	String configFd = config.getServletContext().getRealPath("images");
	//String configFd = application.getRealPath();
	
	System.out.println("configFd:"+configFd);
	
	int maxSize = 1024 * 1024 * 5;
	String encoding = "UTF-8";
	MultipartRequest multi = null;
	
	multi = new MultipartRequest(request, configFd, maxSize, encoding, new DefaultFileRenamePolicy());       
	
	
	/* 폼에 입력한 값 */
	String category_code = multi.getParameter("middle");
	String prod_name = multi.getParameter("prod_name");
	String company = multi.getParameter("company");
	int price = Integer.parseInt(multi.getParameter("price")); 
	int stock = Integer.parseInt(multi.getParameter("stock")); 
	String spec_detail = multi.getParameter("spec_detail");
	String prod_img = multi.getFilesystemName("prod_img");
	String prod_stat = multi.getParameter("prod_stat");
	String prod_date = multi.getParameter("prod_date");
	String pageNum = multi.getParameter("pageNum");
	
	
	System.out.println(spec_detail);
	
	pb.setCategory_code(category_code);
	pb.setProd_name(prod_name);
	pb.setCompany(company);
	pb.setPrice(price);
	pb.setStock(stock);
	pb.setSpec_detail(spec_detail);
	pb.setProd_img(prod_img);
	pb.setProd_stat(prod_stat);
	pb.setProd_date(prod_date);
	
	ProductDao pdao = ProductDao.getInstance();
	
	int cnt = pdao.insertProduct(pb);
	
	String msg, url;
	
	if(cnt>0){ 
		msg = "삽입성공";
		url = request.getContextPath()+"/admin/admin_main.jsp?pageNum="+pageNum;
	}else{
		msg = "삽입실패";
		url = "productForm.jsp";
	}
	
	
	
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>