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

    String content = request.getParameter("content");
    String csrf = request.getParameter("csrf");

    if(mem_num <= 0 || board_num <= 0 || comment_num <= 0
        || !CommunityUtilDao.validToken(session, csrf)){
        response.sendError(403);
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

    CommunityCommentDao dao = CommunityCommentDao.getInstance();

    int cnt = dao.updateComment(comment_num, board_num, mem_num, content);

    if(cnt > 0){

        response.sendRedirect("content.jsp?board_num="
            + board_num + "#comment-" + comment_num);
        return;

    }else if(cnt == 0){
%>
    <script>
        alert("수정할 댓글이 없거나 수정 권한이 없습니다.");
        location.href="content.jsp?board_num=<%=board_num%>#comments";
    </script>
<%
    }else{
%>
    <script>
        alert("댓글 수정에 실패했습니다.");
        location.href="content.jsp?board_num=<%=board_num%>#comments";
    </script>
<%
    }
%>
