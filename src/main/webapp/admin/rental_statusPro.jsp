<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%
    request.setCharacterEncoding("UTF-8");
    
    int rental_num = Integer.parseInt(request.getParameter("rental_num"));
    String rental_status = request.getParameter("rental_status");
    String rental_note =  request.getParameter("rental_note");
    
    RentalDao rdao = RentalDao.getInstance();
    int cnt = rdao.updateRental(rental_num , rental_status , rental_note);
    
     String pageNum = request.getParameter("pageNum");
    String msg, url;
    if (cnt > 0) {
        msg = "변경완료";
        url = "rental_repair.jsp?category=대여&pageNum=" + pageNum;
    } else {
        msg = "변경실패";
        url = "rental_detail.jsp?rental_num=" + rental_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>