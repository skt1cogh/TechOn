<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String category = request.getParameter("category");

    if(session.getAttribute("mem_id") == null){
%>
    <script type="text/javascript">
        alert("게시물 작성은 로그인 후 작성 가능합니다.");
        history.back();
    </script>
<%
        return;
    }
%>

<%@ include file="/common/community_header.jsp" %>

<style>
    .write-box {
        width: 1000px;
        margin: 40px auto;
    }

    .write-table {
        width: 100%;
        border-collapse: collapse;
        border-top: 2px solid black;
    }

    .write-table th {
        width: 15%;
        background: #f5f5f5;
        padding: 15px;
        border-bottom: 1px solid #ddd;
    }

    .write-table td {
        padding: 15px;
        border-bottom: 1px solid #ddd;
    }

    .write-table input[type="text"] {
        width: 95%;
        height: 35px;
        border: 1px solid #ccc;
        padding-left: 10px;
    }

    .write-table select {
        width: 200px;
        height: 35px;
        border: 1px solid #ccc;
        padding-left: 10px;
    }

    .write-table textarea {
        width: 95%;
        height: 350px;
        border: 1px solid #ccc;
        padding: 10px;
        resize: vertical;
    }

    .write-table input[type="file"] {
        padding: 10px 0;
        font-size: 14px;
    }

    .write-buttons {
        text-align: center;
        margin-top: 30px;
    }

    .write-buttons input {
        background: black;
        color: white;
        border: none;
        border-radius: 5px;
        padding: 10px 25px;
        cursor: pointer;
    }
</style>

<script type="text/javascript">
    function check(){
        if(document.myform.category.value == ""){
            alert("게시판을 선택하세요.");
            document.myform.category.focus();
            return false;
        }

        if(document.myform.title.value.trim() == ""){
            alert("제목을 입력하세요.");
            document.myform.title.focus();
            return false;
        }

        if(document.myform.content.value.trim() == ""){
            alert("내용을 입력하세요.");
            document.myform.content.focus();
            return false;
        }

        return true;
    }
</script>

<div class="write-box">

    <h2>게시글 작성</h2>

    <form name="myform" method="post" action="writePro.jsp"
        enctype="multipart/form-data" onsubmit="return check()">

        <table class="write-table">

            <tr>
                <th>게시판 선택</th>
                <td>
                    <select name="category">
                        <option value="">게시판을 선택하세요</option>
                        <option value="free" <%= "free".equals(category) ? "selected" : "" %>>자유 게시판</option>
                        <option value="estimate" <%= "estimate".equals(category) ? "selected" : "" %>>견적 게시판</option>
                        <option value="assembly" <%= "assembly".equals(category) ? "selected" : "" %>>조립 게시판</option>
                        <option value="rental" <%= "rental".equals(category) ? "selected" : "" %>>대여 게시판</option>
                        <option value="info" <%= "info".equals(category) ? "selected" : "" %>>정보 게시판</option>
                        <option value="question" <%= "question".equals(category) ? "selected" : "" %>>질문 게시판</option>
                    </select>
                </td>
            </tr>

            <tr>
                <th>작성자</th>
                <td><%=session.getAttribute("mem_nickname")%></td>
            </tr>

            <tr>
                <th>제목</th>
                <td>
                    <input type="text" name="title">
                </td>
            </tr>

            <tr>
                <th>내용</th>
                <td>
                    <textarea name="content"></textarea>
                </td>
            </tr>

            <tr>
                <th>사진 첨부</th>
                <td>
                    <input type="file" name="image" accept="image/*">
                </td>
            </tr>

        </table>

        <div class="write-buttons">
            <input type="submit" value="등록">
            <input type="button" value="취소"
                onclick="location.href='boardList.jsp?category=<%=category%>'">
        </div>

    </form>
</div>

<%@ include file="/common/footer.jsp" %>