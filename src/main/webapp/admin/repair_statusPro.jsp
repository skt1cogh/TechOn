<%@page import="java.net.URLEncoder"%>
<%@page import="repair.RepairDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    int repair_num = Integer.parseInt(request.getParameter("repair_num").trim());
    String repair_status = request.getParameter("repair_status");
    String diagnosis = request.getParameter("diagnosis");
    if (diagnosis == null) diagnosis = "";

    int repair_cost = 0;
    String costParam = request.getParameter("repair_cost");
    if (costParam != null && !costParam.trim().isEmpty()) {
        try {
            repair_cost = Integer.parseInt(costParam.trim());
        } catch (NumberFormatException e) {
            repair_cost = 0;
        }
    }

    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    RepairDao rdao = RepairDao.getInstance();
    int cnt = rdao.updateRepairAdmin(repair_num, repair_status, repair_cost, diagnosis);

    String encCate = URLEncoder.encode("수리", "UTF-8");
    String msg, url;

    if (cnt > 0) {
        msg = "수리 상태 및 답변이 저장되었습니다.";
        url = "rental_repair.jsp?category=" + encCate + "&pageNum=" + pageNum;
    } else {
        msg = "수리 정보 저장에 실패했습니다.";
        url = "repair_detail.jsp?repair_num=" + repair_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>