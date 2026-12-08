<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ include file="/common/community_header.jsp" %>

<style>
.search-box {
    text-align: center;
    margin: 40px 0;
}

.search-box input[type="text"] {
    width: 400px;
    height: 40px;
    padding: 0 15px;
    border: 1px solid #ccc;
    border-radius: 6px;
    font-size: 15px;
}

.search-box input[type="submit"] {
    height: 40px;
    padding: 0 25px;
    background-color: black;
    color: white;
    border: none;
    border-radius: 6px;
    cursor: pointer;
}

.board-box {
    width: 800px;
    margin: 30px auto;
}

.board-title {
    font-size: 18px;
    font-weight: bold;
    padding: 12px 0;
    border-bottom: 2px solid #354681;
}

.board-table {
    width: 100%;
    border-collapse: collapse;
}

.board-table td {
    padding: 8px 5px;
    border-bottom: 1px solid #ddd;
    font-size: 14px;
}

.board-table img {
    width: 75px;
    height: 50px;
    object-fit: cover;
}

.board-table a {
    color: black;
    text-decoration: none;
}

.board-table a:hover {
    text-decoration: underline;
}

.board-category {
    color: #666;
    font-size: 12px;
    text-align: right;
}

.board-date {
    color: #999;
    font-size: 12px;
    text-align: right;
}
</style>

<div class="search-box">
    <form method="get" action="community_main.jsp">
        <input type="text" name="search" placeholder="검색어를 입력하세요">
        <input type="submit" value="검색">
    </form>
</div>


<div align="center">
    <img src="<%=request.getContextPath()%>/images/ad_banner01.jpg"
         width="800" height="200">
</div>

<div class="board-box">

    <div class="board-title">
        전체 게시글
    </div>
    <table class="board-table">
        <tr>
            <td align="center">
                등록된 게시글이 없습니다.
            </td>
        </tr>
    </table>

</div>

</div>










<%@ include file="/common/footer.jsp" %>