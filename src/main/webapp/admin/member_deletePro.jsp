<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    int mem_num = Integer.parseInt(request.getParameter("mem_num").trim());
    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) pageNum = "1";

    MemberDao mdao = MemberDao.getInstance();
    int cnt = mdao.deleteMember(mem_num);

    String msg, url;
    if (cnt > 0) {
        msg = "회원이 삭제되었습니다.";
        url = "member_list.jsp?pageNum=" + pageNum;
    } else if (cnt == -2) {
        msg = "주문·대여·수리 등 이용 내역이 존재하는 회원은 삭제할 수 없습니다.\\n회원 권한을 '정지회원 (BAN)'으로 변경해 주세요.";
        url = "member_detail.jsp?mem_num=" + mem_num + "&pageNum=" + pageNum;
    } else {
        msg = "회원 삭제에 실패했습니다.";
        url = "member_detail.jsp?mem_num=" + mem_num + "&pageNum=" + pageNum;
    }
%>
<script>
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>