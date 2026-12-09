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

    String content = request.getParameter("content");
    String csrf = request.getParameter("csrf");

    if(mem_num == 0){
%>

    <script>
        alert("로그인 후 댓글을 작성할 수 있습니다.");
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

    if(!CommunityUtilDao.validText(content, 1000)){
%>

    <script>
        alert("댓글을 입력하거나 댓글 길이를 줄여주세요.");
        history.back();
    </script>

<%
        return;
    }

    CommunityDao dao = CommunityDao.getInstance();

    if(dao.getArticle(board_num) == null){
%>

    <script>
        alert("존재하지 않는 게시글입니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    int cnt = dao.insertComment(
        board_num, mem_num, content);

    if(cnt > 0){

        response.sendRedirect(
            "content.jsp?board_num=" + board_num + "#comments");

        return;

    }else{
%>

    <script>
        alert("댓글 등록에 실패했습니다.");
        history.back();
    </script>

<%
    }
%>
