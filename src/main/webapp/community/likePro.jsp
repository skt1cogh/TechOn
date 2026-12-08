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

    CommunityDao dao = CommunityDao.getInstance();

    int cnt = dao.toggleLike(board_num, mem_num);

    if(cnt >= 0){

        response.sendRedirect(
            "content.jsp?board_num=" + board_num);

    }else{
%>

    <script>
        alert("좋아요 처리에 실패했습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }
%>
