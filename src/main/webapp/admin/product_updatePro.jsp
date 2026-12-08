<%@page import="org.apache.commons.collections4.bag.SynchronizedSortedBag"%>
<%@page import="product.ProductDao"%>
<%@page import="product.ProductBean"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%
    // 1. 서버 실제 저장 경로 및 최대 용량(10MB) 설정
    String savePath = application.getRealPath("/images"); // 기존 상품 이미지 저장 폴더명과 동일하게 설정
    File dir = new File(savePath);
    if (!dir.exists()) {
        dir.mkdirs(); // 폴더가 없으면 자동 생성
    }
    int maxSize = 10 * 1024 * 1024;

    // 2. MultipartRequest 생성 (이 줄이 실행되는 순간 서버 폴더에 파일 저장 완료)
    MultipartRequest multi = new MultipartRequest(
        request,
        savePath,
        maxSize,
        "UTF-8",
        new DefaultFileRenamePolicy() // 중복 파일명 자동 변경 (a.jpg -> a1.jpg)
    );

    int prod_num = Integer.parseInt(multi.getParameter("prod_num"));
    String category_code = multi.getParameter("category_code");
    String prod_stat = multi.getParameter("prod_stat");
    String prod_name = multi.getParameter("prod_name");
    String company = multi.getParameter("company");
    int price = Integer.parseInt(multi.getParameter("price"));
    int stock = Integer.parseInt(multi.getParameter("stock"));
    String spec_detail = multi.getParameter("spec_detail");

    // 4. 업로드된 파일명 꺼내기 (새 파일 선택 안 했으면 기존 파일명 유지)
    String newImg = multi.getFilesystemName("prod_img");
    String oldImg = multi.getParameter("old_img");
    String prod_img = (newImg != null) ? newImg : oldImg;

    ProductBean pb = new ProductBean();
    pb.setProd_num(prod_num);
    pb.setCategory_code(category_code);
    pb.setProd_stat(prod_stat);
    pb.setProd_name(prod_name);
    pb.setCompany(company);
    pb.setPrice(price);
    pb.setStock(stock);
    pb.setSpec_detail(spec_detail);
    pb.setProd_img(prod_img);

    ProductDao pdao = ProductDao.getInstance();
    int cnt = pdao.updateProduct(pb);
    
    String pageNum = request.getParameter("pageNum");
    String msg, url;
    if (cnt > 0) {
        msg = "변경완료";
        url = "admin_main.jsp?pageNum=" + pageNum;
    } else {
        msg = "변경실패";
        url = "product_detail.jsp?prod_num=" + prod_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>


