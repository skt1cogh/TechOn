<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int board_num;

    try {
        board_num = Integer.parseInt(request.getParameter("board_num"));
    } catch(Exception e) {
        response.sendRedirect("boardList.jsp");
        return;
    }

    CommunityDao dao = CommunityDao.getInstance();

    CommunityBean cb = dao.getArticle(board_num);

    if(cb == null){
%>
    <script>
        alert("존재하지 않는 게시글입니다.");
        history.back();
    </script>
<%
        return;
    }

    String title = cb.getTitle()
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;");

    String content = cb.getContent()
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;");

    String category = java.net.URLEncoder.encode(
        cb.getCategory(), "UTF-8");
%>

<style>

.content-box {
    width: 1000px;
    margin: 40px auto;
}

.content-title {
    font-size: 26px;
    font-weight: bold;
    padding: 20px 10px;
    border-top: 2px solid black;
    border-bottom: 1px solid #ddd;
}

.content-info {
    padding: 15px 10px;
    font-size: 14px;
    color: #666;
    border-bottom: 1px solid #ddd;
}

.content-info span {
    margin-right: 20px;
}

.content-body {
    min-height: 300px;
    padding: 25px 10px;
    font-size: 16px;
    line-height: 1.8;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
    border-bottom: 1px solid #ddd;
}

.content-buttons {
    margin-top: 20px;
    text-align: right;
}

.content-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 10px 20px;
    cursor: pointer;
}

</style>

<%@ include file="/common/community_header.jsp" %>

<div class="content-box">

    <div class="content-title">
        <%=title%>
    </div>

    <div class="content-info">

        <span>작성자 : <%=cb.getMem_num()%></span>

        <span>작성일 : <%=cb.getReg_date()%></span>

        <span>조회수 : <%=cb.getView_count()%></span>

        <span>좋아요 : <%=cb.getLike_count()%></span>

    </div>

    <div class="content-body"><%=content%></div>

    <div class="content-buttons">

        <input type="button" value="목록" class="content-btn"
            onclick="location.href='boardList.jsp?category=<%=category%>'">

    </div>

</div>

<%@ include file="/common/footer.jsp" %>