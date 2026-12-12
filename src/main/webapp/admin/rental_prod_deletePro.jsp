<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

     <%
    int rental_prod_num = Integer.parseInt(request.getParameter("rental_prod_num"));
    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.isEmpty()) pageNum = "1";

    RentalDao rdao = RentalDao.getInstance();
    int cnt = rdao.deleteRentalProduct(rental_prod_num);

    String msg, url;
    if (cnt > 0) {
        msg = "상품이 삭제되었습니다.";
        url = "rental_repair.jsp?category=대여상품&pageNum=" + pageNum;
    } else if (cnt == -2) {
        msg = "이미 주문 내역이 존재하는 상품은 삭제할 수 없습니다.\\n판매 상태를 '숨김'으로 변경해 주세요.";
        url = "rental_prod_detail.jsp?rental_prod_num=" + rental_prod_num + "&pageNum=" + pageNum;
    } else {
        msg = "상품 삭제에 실패했습니다.";
        url = "rental_prod_detail.jsp?rental_prod_num=" + rental_prod_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>"); 
    location.href = "<%=url%>";
</script>