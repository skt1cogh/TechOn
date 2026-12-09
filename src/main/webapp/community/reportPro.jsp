<%@page import="community.CommunityBean"%>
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

    int board_num = CommunityUtilDao.positiveInt(
        request.getParameter("board_num"));

    String reason = request.getParameter("reason");
    String content = request.getParameter("content");
    String csrf = request.getParameter("csrf");

    if(mem_num == 0){
%>

    <script>
        alert("로그인 후 이용 가능합니다.");
        history.back();
    </script>

<%
        return;
    }

    if(board_num == 0 ||
        !CommunityUtilDao.validToken(session, csrf)){
%>

    <script>
        alert("잘못된 요청입니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    if(!CommunityUtilDao.validReason(reason)){
%>

    <script>
        alert("신고 사유를 선택해주세요.");
        history.back();
    </script>

<%
        return;
    }

    if(content != null && !content.trim().isEmpty()
        && !CommunityUtilDao.validText(content, 1000)){
%>

    <script>
        alert("상세 신고 내용이 너무 깁니다.");
        history.back();
    </script>

<%
        return;
    }

    CommunityDao dao = CommunityDao.getInstance();

    CommunityBean cb = dao.getArticle(board_num);

    if(cb == null){
%>

    <script>
        alert("존재하지 않는 게시글입니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    if(mem_num == cb.getMem_num()){
%>

    <script>
        alert("본인의 게시글은 신고할 수 없습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
        return;
    }

    int cnt = dao.insertReport(
        board_num, mem_num, reason, content);

    if(cnt > 0){
%>

    <script>
        alert("신고가 정상적으로 접수되었습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }else if(cnt == 0){
%>

    <script>
        alert("이미 신고한 게시글입니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }else{
%>

    <script>
        alert("신고 접수에 실패했습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }
%>
