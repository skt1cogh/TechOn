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

<%@ include file="/common/footer.jsp" %>