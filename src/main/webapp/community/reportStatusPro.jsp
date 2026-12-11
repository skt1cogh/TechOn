<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    int mem_num = CommunityUtilDao.memberNum(session);

    int report_num = CommunityUtilDao.positiveInt(
        request.getParameter("report_num"));

    int currentPage = Math.max(1, CommunityUtilDao.positiveInt(
        request.getParameter("pageNum")));

    String status = request.getParameter("status");
    String csrf = request.getParameter("csrf");

    CommunityDao dao = CommunityDao.getInstance();

    if(!dao.isAdmin(mem_num)){
%>

    <script>
        alert("관리자만 접근할 수 있습니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    if(report_num == 0 ||
        !CommunityUtilDao.validToken(session, csrf)){
%>

    <script>
        alert("잘못된 요청입니다.");
        location.href="reportList.jsp?pageNum=<%=currentPage%>";
    </script>

<%
        return;
    }

    if(!"차단".equals(status) && !"삭제".equals(status)
        && !"복구".equals(status)){
%>

    <script>
        alert("잘못된 처리 상태입니다.");
        location.href="reportList.jsp?pageNum=<%=currentPage%>";
    </script>

<%
        return;
    }

    int cnt = dao.updateReportStatus(
        report_num, mem_num, status);

    if(cnt > 0){
%>

    <script>
        alert("<%="복구".equals(status) ? "게시글이 복구되었습니다." : "신고 처리 상태가 변경되었습니다."%>");
        location.href="reportList.jsp?pageNum=<%=currentPage%>";
    </script>

<%
    }else if(cnt == 0){
%>

    <script>
        alert("존재하지 않는 신고이거나 처리 권한이 없거나 이미 정상 상태입니다.");
        location.href="reportList.jsp?pageNum=<%=currentPage%>";
    </script>

<%
    }else{
%>

    <script>
        alert("신고 처리 상태 변경에 실패했습니다.");
        location.href="reportList.jsp?pageNum=<%=currentPage%>";
    </script>

<%
    }
%>
