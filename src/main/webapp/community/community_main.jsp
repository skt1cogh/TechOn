<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String search = request.getParameter("search");

    if(search == null){
        search = "";
    }

    CommunityDao dao = CommunityDao.getInstance();

    ArrayList<CommunityBean> lists =
        dao.getArticles("", search);

    // 페이징: 한 페이지에 10개, 페이지 번호 10개씩 출력
    int pageSize = 10;
    int pageBlock = 10;
    int totalCount = lists.size();

    int pageCount = totalCount / pageSize
        + (totalCount % pageSize == 0 ? 0 : 1);

    int currentPage = CommunityUtilDao.positiveInt(
        request.getParameter("pageNum"));

    if(currentPage < 1){
        currentPage = 1;
    }

    if(currentPage > Math.max(1, pageCount)){
        currentPage = Math.max(1, pageCount);
    }

    int startRow = (currentPage - 1) * pageSize;

    int endRow = startRow
        + Math.min(pageSize, totalCount - startRow);

    int startPage =
        ((currentPage - 1) / pageBlock) * pageBlock + 1;

    int endPage =
        Math.min(startPage + pageBlock - 1, pageCount);

    String pageUrl = "community_main.jsp?search="
        + CommunityUtilDao.url(search) + "&amp;pageNum=";
%>

<style>

.community-search {
    text-align: center;
    margin-top: 30px;
}

.community-search input[type="text"] {
    width: 400px;
    max-width: 70%;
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

/* 페이지 번호 */

.list-pagination {
    display: flex;
    justify-content: center;
    align-items: center;
    flex-wrap: wrap;
    gap: 5px;
    margin: 25px 0 15px;
}

.list-pagination a,
.list-pagination strong {
    display: inline-block;
    min-width: 32px;
    padding: 8px 10px;
    border: 1px solid #ddd;
    border-radius: 4px;
    color: #333;
    font-size: 14px;
    text-align: center;
    text-decoration: none;
}

.list-pagination a:hover {
    background-color: #f5f5f5;
    color: #2563eb;
}

.list-pagination strong {
    background-color: black;
    border-color: black;
    color: white;
}

</style>

<%@ include file="/common/community_header.jsp" %>

<!-- 검색창 -->

<div class="community-search">

    <form method="get" action="community_main.jsp">

        <input type="text" name="search"
            placeholder="검색어를 입력하세요"
            value="<%=CommunityUtilDao.html(search)%>">

        <input type="submit" value="검색">

    </form>

</div>

<!-- 광고 배너 -->

<div class="ad-banner">

    <img src="<%=request.getContextPath()%>/images/ad_banner01.jpg"
        alt="광고 배너">

</div>

<!-- 전체 게시글 -->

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

        <% if(totalCount == 0){ %>

            <tr>
                <td colspan="7" height="100">
                    등록된 게시글이 없습니다.
                </td>
            </tr>

        <% }else{

            for(int row = startRow; row < endRow; row++){

                CommunityBean cb = lists.get(row);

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

    <!-- 페이지 번호 -->

    <% if(pageCount > 0){ %>

        <div class="list-pagination">

            <% if(startPage > 1){ %>

                <a href="<%=pageUrl%><%=startPage - 1%>">
                    이전
                </a>

            <% } %>

            <%
                for(int i = startPage; i <= endPage; i++){

                    if(i == currentPage){
            %>

                <strong aria-current="page">
                    <%=i%>
                </strong>

            <% }else{ %>

                <a href="<%=pageUrl%><%=i%>">
                    <%=i%>
                </a>

            <%
                    }
                }
            %>

            <% if(endPage < pageCount){ %>

                <a href="<%=pageUrl%><%=endPage + 1%>">
                    다음
                </a>

            <% } %>

        </div>

    <% } %>

    <!-- 글쓰기 버튼 -->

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