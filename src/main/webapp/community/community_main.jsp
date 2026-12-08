<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    CommunityDao dao = CommunityDao.getInstance();

    ArrayList<CommunityBean> lists = dao.getArticles("");
%>

<style>

.community-search {
    text-align: center;
    margin-top: 30px;
}

.community-search input[type="text"] {
    width: 400px;
    height: 35px;
    padding: 0 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.community-search input[type="submit"] {
    height: 35px;
    padding: 0 20px;
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    cursor: pointer;
}

.ad-banner {
    text-align: center;
    margin: 30px auto;
}

.ad-banner img {
    width: 800px;
    height: 200px;
    max-width: 95%;
    object-fit: contain;
}

.board-box {
    width: 900px;
    max-width: 95%;
    margin: 30px auto;
}

.board-title {
    font-size: 24px;
    font-weight: bold;
    text-align: center;
    margin-bottom: 20px;
}

.board-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
    table-layout: fixed;
}

.board-table th {
    background-color: #f5f5f5;
    padding: 10px 5px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
    text-align: center;
}

.board-table td {
    padding: 10px 5px;
    border-bottom: 1px solid #ddd;
    font-size: 13px;
    text-align: center;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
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

<div class="community-search">

    <form method="get" action="boardList.jsp">

        <input type="text" name="search"
            placeholder="검색어를 입력하세요">

        <input type="submit" value="검색">

    </form>

</div>

<div class="ad-banner">

    <img src="<%=request.getContextPath()%>/images/ad_banner01.jpg">

</div>

<div class="board-box">

    <div class="board-title">
        전체게시글
    </div>

    <table class="board-table" cellspacing="0">

        <tr>
            <th width="7%">번호</th>
            <th width="10%">게시판</th>
            <th width="35%">제목</th>
            <th width="15%">작성자</th>
            <th width="15%">작성일</th>
            <th width="9%">조회수</th>
            <th width="9%">좋아요</th>
        </tr>

        <%
            if(lists.size() == 0){
        %>

        <tr>
            <td colspan="7" height="100">
                등록된 게시글이 없습니다.
            </td>
        </tr>

        <%
            }else{

                for(CommunityBean cb : lists){

                    String category = cb.getCategory();
                    String boardName = category;

                    if("free".equals(category)){
                        boardName = "자유";

                    }else if("estimate".equals(category)){
                        boardName = "견적";

                    }else if("assembly".equals(category)){
                        boardName = "조립";

                    }else if("rental".equals(category)){
                        boardName = "대여";

                    }else if("info".equals(category)){
                        boardName = "정보";

                    }else if("question".equals(category)){
                        boardName = "질문";

                    }else if("review".equals(category)){
                        boardName = "리뷰";

                    }else if("benchmark".equals(category)){
                        boardName = "벤치마크";

                    }else if("notice".equals(category)){
                        boardName = "공지사항";

                    }else if("inquiry".equals(category)){
                        boardName = "문의사항";

                    }else if("suggestion".equals(category)){
                        boardName = "요구";
                    }
        %>

        <tr>

            <td>
                <%=cb.getBoard_num()%>
            </td>

            <td>
                <%=CommunityUtilDao.html(boardName)%>
            </td>

            <td>
                <a href="content.jsp?board_num=<%=cb.getBoard_num()%>">
                    <%=CommunityUtilDao.html(cb.getTitle())%>
                </a>
            </td>

            <td>
                <%=CommunityUtilDao.html(cb.getNickname())%>
            </td>

            <td>
                <%=cb.getReg_date()%>
            </td>

            <td>
                <%=cb.getView_count()%>
            </td>

            <td>
                <%=cb.getLike_count()%>
            </td>

        </tr>

        <%
                }
            }
        %>

    </table>

    <div align="right" style="margin-top:15px;">

        <% if(session.getAttribute("mem_id") == null){ %>

            <input type="button" value="글쓰기"
                class="write-btn"
                onclick="alert('게시물 작성은 로그인 후 작성 가능합니다.');">

        <% }else{ %>

            <input type="button" value="글쓰기"
                class="write-btn"
                onclick="location.href='writeForm.jsp'">

        <% } %>

    </div>

</div>

<%@ include file="/common/footer.jsp" %>