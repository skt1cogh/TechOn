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

    String csrf = request.getParameter("csrf");

    if(mem_num == 0){
%>

    <script>
        alert("로그인 후 이용 가능합니다.");
        location.href="boardList.jsp";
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

    if(mem_num != cb.getMem_num() && !dao.isAdmin(mem_num)){
%>

    <script>
        alert("게시글 삭제 권한이 없습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
        return;
    }

    String category = cb.getCategory();

    int cnt = dao.deleteArticle(board_num, mem_num);

    if(cnt > 0){
%>

    <script>
        alert("게시글이 삭제되었습니다.");
        location.href="boardList.jsp?category=<%=CommunityUtilDao.url(category)%>";
    </script>

<%
    }else{
%>

    <script>
        alert("게시글 삭제에 실패했습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }
%>
