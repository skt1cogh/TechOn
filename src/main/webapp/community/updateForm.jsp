<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int board_num = CommunityUtilDao.positiveInt(
        request.getParameter("board_num"));

    int mem_num = CommunityUtilDao.memberNum(session);

    CommunityDao dao = CommunityDao.getInstance();

    CommunityBean cb = dao.getArticle(board_num);

    if(cb == null){
%>

    <script>
        alert("존재하지 않는 게시글입니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    if(mem_num == 0 || mem_num != cb.getMem_num()){
%>

    <script>
        alert("게시글 수정 권한이 없습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>

<%
        return;
    }

    ArrayList<String> images = dao.getImageNames(board_num);

%>

<style>

.update-box {
    width: 1000px;
    margin: 40px auto;
}

.update-title {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 20px;
}

.update-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.update-table th {
    width: 15%;
    background-color: #f5f5f5;
    padding: 15px;
    border-bottom: 1px solid #ddd;
}

.update-table td {
    padding: 15px;
    border-bottom: 1px solid #ddd;
}

.update-table input[type="text"] {
    width: 95%;
    height: 35px;
    padding: 0 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.update-table textarea {
    width: 95%;
    height: 350px;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    resize: vertical;
}

.update-image {
    max-width: 200px;
    max-height: 200px;
    margin: 5px;
    display: block;
}

.update-image-item {
    display: inline-block;
    vertical-align: top;
    padding: 10px;
    margin: 5px;
    border: 1px solid #ddd;
    border-radius: 5px;
}

.update-image-item label {
    color: #b91c1c;
    cursor: pointer;
}

.update-image-help {
    font-size: 13px;
    color: #666;
    margin-top: 10px;
}

.update-buttons {
    text-align: center;
    margin-top: 25px;
}

.update-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 10px 25px;
    cursor: pointer;
}

</style>

<script type="text/javascript">

    function check(){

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

<%@ include file="/common/community_header.jsp" %>

<div class="update-box">

    <div class="update-title">

        게시글 수정

    </div>

    <form name="myform" method="post"
        action="updatePro.jsp"
        enctype="multipart/form-data"
        onsubmit="return check()">

        <input type="hidden" name="board_num"
            value="<%=board_num%>">

        <input type="hidden" name="csrf"
            value="<%=CommunityUtilDao.csrf(session)%>">

        <table class="update-table">

            <tr>

                <th>작성자</th>

                <td>

                    <%=CommunityUtilDao.html(cb.getNickname())%>

                </td>

            </tr>

            <tr>

                <th>제목</th>

                <td>

                    <input type="text" name="title"
                        maxlength="200"
                        value="<%=CommunityUtilDao.html(cb.getTitle())%>">

                </td>

            </tr>

            <tr>

                <th>내용</th>

                <td>

                    <textarea name="content"
                        maxlength="4000"><%=CommunityUtilDao.html(cb.getContent())%></textarea>

                </td>

            </tr>

            <!-- 기존 첨부 사진 출력 -->

            <tr>

                <th>첨부 사진</th>

                <td>

                    <% if(images == null || images.size() == 0){ %>

                        첨부된 사진이 없습니다.

                    <% }else{ %>

                        <%
                            for(String image_name : images){

                                if(image_name == null
                                    || image_name.trim().isEmpty()
                                    || image_name.contains("/")
                                    || image_name.contains("\\")
                                    || image_name.contains(":")
                                    || ".".equals(image_name)
                                    || "..".equals(image_name)){

                                    continue;
                                }

                                String imageUrl =
                                    request.getContextPath()
                                    + "/images/"
                                    + CommunityUtilDao.url(image_name)
                                        .replace("+", "%20");
                        %>

                        <div class="update-image-item">

                            <img class="update-image"
                                src="<%=CommunityUtilDao.html(imageUrl)%>"
                                alt="첨부 사진"
                                onerror="this.style.display='none';
                                this.nextElementSibling.style.display='block';">

                            <span style="display:none; color:red;">

                                이미지 파일을 불러올 수 없습니다.
                                (<%=CommunityUtilDao.html(image_name)%>)

                            </span>

                            <label>
                                <input type="checkbox" name="delete_image"
                                    value="<%=CommunityUtilDao.html(image_name)%>">
                                사진 삭제
                            </label>

                        </div>

                        <% } %>

                    <% } %>

                </td>

            </tr>

            <tr>
                <th>새 사진 첨부</th>
                <td>
                    <input type="file" name="image"
                        accept="image/jpeg,image/png,image/gif,image/webp">
                    <div class="update-image-help">
                        JPG, PNG, GIF, WEBP / 요청 전체 10MB 이내<br>
                        기존 사진은 삭제를 체크하지 않으면 유지됩니다.<br>
                        새 사진은 수정 버튼을 누르면 추가됩니다.
                    </div>
                </td>
            </tr>

        </table>

        <div class="update-buttons">

            <input type="submit" value="수정"
                class="update-btn">

            <input type="button" value="취소"
                class="update-btn"
                onclick="location.href='content.jsp?board_num=<%=board_num%>'">

        </div>

    </form>

</div>

<%@ include file="/common/footer.jsp" %>