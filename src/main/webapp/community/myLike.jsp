<%@page import="java.util.ArrayList"%>
<%@page import="community.MyActivityBean"%>
<%@page import="community.MyActivityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
        response.sendRedirect(request.getContextPath() + "/member/login.jsp");
        return;
    }

    MyActivityDao dao = MyActivityDao.getInstance();
    ArrayList<MyActivityBean> lists = dao.getMyLikes(mem_num);

    // 페이징: 한 페이지에 10개, 페이지 번호는 10개씩 표시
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
    int endRow = startRow + Math.min(pageSize, totalCount - startRow);
    int startPage = ((currentPage - 1) / pageBlock) * pageBlock + 1;
    int endPage = Math.min(startPage + pageBlock - 1, pageCount);

%>

<style>
.activity-layout {
    width: 1200px;
    max-width: 95%;
    margin: 40px auto;
    display: flex;
    align-items: flex-start;
    gap: 40px;
    font-family: 'Pretendard', 'Noto Sans KR', '맑은 고딕', sans-serif;
}
.activity-layout > .mypage-left {
    flex-shrink: 0;
}
.activity-main {
    flex: 1;
    min-width: 0;
}
.activity-title {
    font-size: 24px;
    font-weight: bold;
    margin: 0 0 25px;
}
.activity-count {
    text-align: right;
    font-size: 14px;
    color: #555;
    margin-bottom: 12px;
}
.activity-table-wrap { overflow-x: auto; }
.activity-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
    table-layout: fixed;
}
.activity-table th {
    background-color: #f5f5f5;
    padding: 12px 5px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
    text-align: center;
}
.activity-table td {
    padding: 15px 8px;
    border-bottom: 1px solid #ddd;
    text-align: center;
    font-size: 13px;
    overflow-wrap: anywhere;
}
.activity-table a { color: black; text-decoration: none; }
.activity-table a:hover { color: #2563eb; text-decoration: underline; }
.activity-table tr:hover td { background-color: #fafafa; }
.activity-text { white-space: pre-wrap; }
.activity-bottom { text-align: center; margin-top: 25px; }
.activity-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 10px 25px;
    cursor: pointer;
}
.activity-hidden { color: #888; }
.activity-wait { color: #d97706; font-weight: bold; }
.activity-block { color: #b45309; font-weight: bold; }
.activity-delete { color: #dc2626; font-weight: bold; }
.activity-restore { color: #15803d; font-weight: bold; }
@media (max-width: 800px) {
    .activity-layout { flex-direction: column; gap: 20px; }
    .activity-main { width: 100%; }
    .activity-table { min-width: 650px; }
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

<jsp:include page="/common/community_header.jsp"/>

<div class="activity-layout">
    <jsp:include page="mypage_left.jsp"/>
    <div class="activity-main">
        <h2 class="activity-title">좋아요한 게시글</h2>
        <div class="activity-count">총 <%=lists.size()%>건</div>
        <div class="activity-table-wrap">
            <table class="activity-table">
                <tr>
                    <th width="9%">번호</th>
                    <th width="13%">게시판</th>
                    <th width="35%">게시글 제목</th>
                    <th width="15%">작성자</th>
                    <th width="10%">좋아요</th>
                    <th width="18%">좋아요 날짜</th>
                </tr>
                <% if(lists.isEmpty()){ %>
                    <tr>
                        <td colspan="6" height="100">좋아요한 게시글이 없습니다.</td>
                    </tr>
                <% }else{
                    for(int row = startRow; row < endRow; row++){
                        MyActivityBean mb = lists.get(row);
                %>
                    <tr>
                        <td><%=mb.getNum()%></td>
                        <td><%=CommunityUtilDao.html(mb.getCategoryName())%></td>
                        <td><a href="content.jsp?board_num=<%=mb.getBoard_num()%>"><%=CommunityUtilDao.html(mb.getTitle())%></a></td>
                        <td><%=CommunityUtilDao.html(mb.getNickname())%></td>
                        <td><%=mb.getLike_count()%></td>
                        <td><%=mb.getReg_date()%></td>
                    </tr>
                <%  }
                   } %>
            </table>
        </div>

<% if(pageCount > 0){ %>
    <nav class="list-pagination" aria-label="페이지 이동">

        <% if(startPage > 1){ %>
            <a href="myLike.jsp?pageNum=<%=startPage - 1%>">이전</a>
        <% } %>

        <% for(int p = startPage; p <= endPage; p++){ %>
            <% if(p == currentPage){ %>
                <strong aria-current="page"><%=p%></strong>
            <% }else{ %>
                <a href="myLike.jsp?pageNum=<%=p%>"><%=p%></a>
            <% } %>
        <% } %>

        <% if(endPage < pageCount){ %>
            <a href="myLike.jsp?pageNum=<%=endPage + 1%>">다음</a>
        <% } %>

    </nav>
<% } %>

        <div class="activity-bottom">
            <input type="button" value="마이페이지" class="activity-btn"
                onclick="location.href='mypage_main.jsp'">
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
