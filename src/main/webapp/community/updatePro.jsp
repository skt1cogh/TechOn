<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<jsp:useBean id="cb" class="community.CommunityBean"/>

<%
    request.setCharacterEncoding("UTF-8");

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    int mem_num = CommunityUtilDao.memberNum(session);

    int board_num = CommunityUtilDao.positiveInt(
        request.getParameter("board_num"));

    String title = request.getParameter("title");
    String content = request.getParameter("content");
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

    if(!CommunityUtilDao.validText(title, 200)
        || !CommunityUtilDao.validText(content, 4000)){
%>

    <script>
        alert("제목 또는 내용을 확인해주세요.");
        history.back();
    </script>

<%
        return;
    }

    cb.setBoard_num(board_num);
    cb.setMem_num(mem_num);
    cb.setTitle(title);
    cb.setContent(content);

    CommunityDao dao = CommunityDao.getInstance();

    int cnt = dao.updateArticle(cb);

    if(cnt > 0){
%>

    <script>
        alert("게시글이 수정되었습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
    }else if(cnt == 0){
%>

    <script>
        alert("게시글이 존재하지 않거나 수정 권한이 없습니다.");
        location.href="boardList.jsp";
    </script>

<%
    }else{
%>

    <script>
        alert("게시글 수정에 실패했습니다.");
        history.back();
    </script>

<%
    }
%>
