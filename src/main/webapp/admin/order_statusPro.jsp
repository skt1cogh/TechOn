<%@page import="estimate.OrderDao"%>
<%@page import="java.net.URLEncoder"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    int order_num = Integer.parseInt(request.getParameter("order_num").trim());
    String order_status = request.getParameter("order_status");
    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    OrderDao odao = OrderDao.getInstance();
    int cnt = odao.updateOrderStatus(order_num, order_status);

    String encCate = URLEncoder.encode("주문내역", "UTF-8");
    String msg, url;

    if (cnt > 0) {
        msg = "주문 상태가 변경되었습니다.";
        url = "member_list.jsp?category=" + encCate + "&pageNum=" + pageNum;
    } else {
        msg = "주문 상태 변경에 실패했습니다.";
        url = "order_detail.jsp?order_num=" + order_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>