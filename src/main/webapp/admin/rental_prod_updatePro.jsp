<%@page import="java.io.File"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 이미지 저장 경로 설정 (실제 /images 폴더)
    String savePath = application.getRealPath("/images");
    File saveDir = new File(savePath);
    if (!saveDir.exists()) {
        saveDir.mkdirs();
    }

    int maxSize = 10 * 1024 * 1024; // 10MB
    String encType = "UTF-8";

    MultipartRequest multi = new MultipartRequest(
        request,
        savePath,
        maxSize,
        encType,
        new DefaultFileRenamePolicy()
    );

    // 2. 파라미터 수신
    String pageNum = multi.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    int rental_prod_num = Integer.parseInt(multi.getParameter("rental_prod_num").trim());
    String category_code = multi.getParameter("category_code");
    String model_name = multi.getParameter("model_name");
    int day_price = Integer.parseInt(multi.getParameter("day_price").trim());
    String rental_detail = multi.getParameter("rental_detail");
    String old_img = multi.getParameter("old_img");
    if (old_img == null) old_img = "";

    // 3. 새 이미지 업로드 여부 확인 (새 파일이 없으면 기존 파일 유지)
    String new_img = multi.getFilesystemName("rental_img");
    String final_img = (new_img != null && !new_img.trim().isEmpty()) ? new_img : old_img;

    // 4. Bean 세팅 및 DB 수정
    RentalBean rpb = new RentalBean();
    rpb.setRental_prod_num(rental_prod_num);
    rpb.setCategory_code(category_code);
    rpb.setModel_name(model_name);
    rpb.setDay_price(day_price);
    rpb.setRental_img(final_img);
    rpb.setRental_detail(rental_detail);

    RentalDao rdao = RentalDao.getInstance();
    int cnt = rdao.updateRentalProduct(rpb);

    String encCate = URLEncoder.encode("대여상품", "UTF-8");
    String msg, url;

    if (cnt > 0) {
        if (new_img != null && !old_img.isEmpty() && !old_img.equals(new_img)) {
            File oldFile = new File(savePath, old_img);
            if (oldFile.exists()) {
                oldFile.delete();
            }
        }
        msg = "대여 물품이 수정되었습니다.";
        url = "rental_repair.jsp?category=" + encCate + "&pageNum=" + pageNum;
    } else {
        if (new_img != null) {
            File newFile = new File(savePath, new_img);
            if (newFile.exists()) {
                newFile.delete();
            }
        }
        msg = "대여 물품 수정에 실패했습니다.";
        url = "rental_prod_detail.jsp?rental_prod_num=" + rental_prod_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>