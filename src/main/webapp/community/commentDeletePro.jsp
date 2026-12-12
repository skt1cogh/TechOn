<%@page import="community.CommunityCommentDao"%>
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
    int comment_num = CommunityUtilDao.positiveInt(
        request.getParameter("comment_num"));

    String csrf = request.getParameter("csrf");

    if(mem_num <= 0){
%>
    <script>
        alert("로그인 후 이용 가능합니다.");
        location.href="boardList.jsp";
    </script>
<%
        return;
    }

    if(board_num <= 0 || comment_num <= 0
        || !CommunityUtilDao.validToken(session, csrf)){

        response.sendError(403);
        return;
    }

    CommunityCommentDao dao = CommunityCommentDao.getInstance();

    int cnt = dao.deleteComment(comment_num, board_num, mem_num);

    if(cnt > 0){

        response.sendRedirect("content.jsp?board_num="
            + board_num + "#comments");
        return;

    }else if(cnt == 0){
%>
    <script>
        alert("삭제할 댓글이 없거나 삭제 권한이 없습니다.");
        location.href="content.jsp?board_num=<%=board_num%>#comments";
    </script>
<%
    }else{
%>
    <script>
        alert("댓글 삭제에 실패했습니다.");
        location.href="content.jsp?board_num=<%=board_num%>#comments";
    </script>
<%
    }
%>
