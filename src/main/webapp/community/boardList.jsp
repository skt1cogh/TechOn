<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<style>

.board-search {
    text-align: center;
    margin-top: 30px;
}

.board-search input[type="text"] {
    width: 300px;
    height: 35px;
    padding: 0 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.board-search input[type="submit"] {
    height: 35px;
    padding: 0 20px;
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    cursor: pointer;
}

.board-box {
    width: 1000px;
    margin: 40px auto;
}

.board-title {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 20px;
}

.board-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.board-table th {
    background-color: #f5f5f5;
    padding: 12px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
}

.board-table td {
    padding: 12px;
    border-bottom: 1px solid #ddd;
    text-align: center;
    font-size: 14px;
}

.board-table a {
    color: black;
    text-decoration: none;
}

.board-table a:hover {
    text-decoration: underline;
}

.board-table tr:hover td {
    background-color: #fafafa;
}

.write-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 10px 20px;
    cursor: pointer;
}

</style>

<%@ include file="/common/community_header.jsp" %>

<%
    String category = request.getParameter("category");
    String search = request.getParameter("search");

    if(search == null){
        search = "";
    }

    String boardName = "";

    if("hot".equals(category)){
        boardName = "HOT 게시판";

    }else if("free".equals(category)){
        boardName = "자유 게시판";

    }else if("estimate".equals(category)){
        boardName = "견적 게시판";

    }else if("assembly".equals(category)){
        boardName = "조립 게시판";

    }else if("rental".equals(category)){
        boardName = "대여 게시판";

    }else if("info".equals(category)){
        boardName = "정보 게시판";

    }else if("question".equals(category)){
        boardName = "질문 게시판";

    }else if("review".equals(category)){
        boardName = "리뷰";

    }else if("benchmark".equals(category)){
        boardName = "벤치마크";

    }else if("notice".equals(category)){
        boardName = "공지사항";

    }else if("inquiry".equals(category)){
        boardName = "문의사항";

    }else if("suggestion".equals(category)){
        boardName = "요구 게시판";

    }else{
        boardName = "전체 게시판";
        category = "";
    }

    CommunityDao dao = CommunityDao.getInstance();

    ArrayList<CommunityBean> lists =
        dao.getArticles(category, search);

    int mem_num = CommunityUtilDao.memberNum(session);

    boolean admin = dao.isAdmin(mem_num);
%>

<div class="board-box">

    <div class="board-title">
        <%=boardName%>
    </div>

    <table class="board-table">

        <tr>
            <th width="8%">번호</th>
            <th width="42%">제목</th>
            <th width="15%">작성자</th>
            <th width="15%">작성일</th>
            <th width="10%">조회수</th>
            <th width="10%">좋아요</th>
        </tr>

        <%
            if(lists.size() == 0){
        %>

        <tr>
            <td colspan="6" height="150">
                등록된 게시글이 없습니다.
            </td>
        </tr>

        <%
            }else{

                for(CommunityBean cb : lists){
        %>

        <tr>
            <td><%=cb.getBoard_num()%></td>

            <td style="text-align: left;">
                <a href="content.jsp?board_num=<%=cb.getBoard_num()%>">
                    <%=CommunityUtilDao.html(cb.getTitle())%>
                </a>
            </td>

            <td>
                <%=CommunityUtilDao.html(cb.getNickname())%>
            </td>

            <td><%=cb.getReg_date()%></td>

            <td><%=cb.getView_count()%></td>

            <td><%=cb.getLike_count()%></td>
        </tr>

        <%
                }
            }
        %>

    </table>

    <div align="right" style="margin-top: 15px;">

        <% if(admin){ %>

            <input type="button" value="신고 관리"
                class="write-btn"
                onclick="location.href='reportList.jsp'">

        <% } %>

        <% if(dao.isAdminCategory(category) && !admin){ %>

            <input type="button" value="글쓰기"
                class="write-btn"
                onclick="alert('관리자만 작성할 수 있는 게시판입니다.');">

        <% }else if(mem_num == 0){ %>

            <input type="button" value="글쓰기"
                class="write-btn"
                onclick="alert('게시물 작성은 로그인 후 작성 가능합니다.');">

        <% }else{ %>

            <input type="button" value="글쓰기"
                class="write-btn"
                onclick="location.href='writeForm.jsp?category=<%=CommunityUtilDao.url(category)%>'">

        <% } %>

    </div>

    <div class="board-search">

        <form method="get" action="boardList.jsp">

            <input type="hidden" name="category"
                value="<%=CommunityUtilDao.html(category)%>">

            <input type="text" name="search"
                placeholder="검색어를 입력하세요"
                value="<%=CommunityUtilDao.html(search)%>">

            <input type="submit" value="검색">

        </form>

    </div>

</div>

<%@ include file="/common/footer.jsp" %>
