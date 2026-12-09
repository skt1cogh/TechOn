<%@page import="community.CommunityUtilDao"%>
<%@page import="community.CommunityDao"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num == 0){
%>

    <script>
        alert("게시물 작성은 로그인 후 작성 가능합니다.");
        history.back();
    </script>

<%
        return;
    }

    CommunityDao dao = CommunityDao.getInstance();

    boolean admin = dao.isAdmin(mem_num);

    String category = request.getParameter("category");

    if(!CommunityUtilDao.validCategory(category)
        || (dao.isAdminCategory(category) && !admin)){
        category = "";
    }

    // [파트 3] 견적서 공유로 들어왔을 때 (내 견적서만)
    int est_num = CommunityUtilDao.positiveInt(
        request.getParameter("est_num"));

    if(est_num > 0){

        EstimateBean eb = EstimateDao.getInstance().getEstimate(est_num);

        if(eb == null || eb.getMem_num() != mem_num){
            est_num = 0;
        }else if(category.equals("")){
            category = "estimate";
        }
    }
%>

<style>

.write-box {
    width: 1000px;
    margin: 40px auto;
}

.write-title {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 20px;
}

.write-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.write-table th {
    width: 15%;
    background-color: #f5f5f5;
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
    padding: 0 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.write-table select {
    width: 200px;
    height: 35px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.write-table textarea {
    width: 95%;
    height: 350px;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    resize: vertical;
}

.write-table input[type="file"] {
    padding: 5px;
}

.write-buttons {
    text-align: center;
    margin-top: 25px;
}

.write-btn {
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

<%@ include file="/common/community_header.jsp" %>

<div class="write-box">

    <div class="write-title">
        게시글 작성
    </div>

    <form name="myform" method="post"
        action="writePro.jsp"
        enctype="multipart/form-data"
        onsubmit="return check()">

        <input type="hidden" name="csrf"
            value="<%=CommunityUtilDao.csrf(session)%>">

        <%-- [파트 3] 공유할 견적서 번호 --%>
        <input type="hidden" name="est_num"
            value="<%=est_num > 0 ? est_num + "" : ""%>">

        <table class="write-table">

            <tr>
                <th>게시판</th>

                <td>

                    <select name="category">

                        <option value="">게시판 선택</option>

                        <option value="free"
                            <%="free".equals(category) ? "selected" : ""%>>
                            자유 게시판
                        </option>

                        <option value="estimate"
                            <%="estimate".equals(category) ? "selected" : ""%>>
                            견적 게시판
                        </option>

                        <option value="assembly"
                            <%="assembly".equals(category) ? "selected" : ""%>>
                            조립 게시판
                        </option>

                        <option value="rental"
                            <%="rental".equals(category) ? "selected" : ""%>>
                            대여 게시판
                        </option>

                        <option value="info"
                            <%="info".equals(category) ? "selected" : ""%>>
                            정보 게시판
                        </option>

                        <option value="question"
                            <%="question".equals(category) ? "selected" : ""%>>
                            질문 게시판
                        </option>

                        <% if(admin){ %>

                        <option value="review"
                            <%="review".equals(category) ? "selected" : ""%>>
                            리뷰
                        </option>

                        <option value="benchmark"
                            <%="benchmark".equals(category) ? "selected" : ""%>>
                            벤치마크
                        </option>

                        <option value="notice"
                            <%="notice".equals(category) ? "selected" : ""%>>
                            공지사항
                        </option>

                        <% } %>

                        <option value="inquiry"
                            <%="inquiry".equals(category) ? "selected" : ""%>>
                            문의사항
                        </option>

                        <option value="suggestion"
                            <%="suggestion".equals(category) ? "selected" : ""%>>
                            요구 게시판
                        </option>

                    </select>

                </td>
            </tr>

            <tr>
                <th>작성자</th>

                <td>
                    <%=CommunityUtilDao.html(
                        (String)session.getAttribute("mem_nickname"))%>
                </td>
            </tr>

            <tr>
                <th>제목</th>

                <td>
                    <input type="text" name="title"
                        maxlength="200"
                        placeholder="제목을 입력하세요">
                </td>
            </tr>

            <tr>
                <th>내용</th>

                <td>
                    <textarea name="content"
                        maxlength="4000"
                        placeholder="내용을 입력하세요"></textarea>
                </td>
            </tr>

            <%-- [파트 3] 공유할 견적서 미리보기 --%>
            <% if(est_num > 0){ %>

            <tr>
                <th>첨부 견적서</th>

                <td>
                    <jsp:include page="/estimate/estimateBox.jsp">
                        <jsp:param name="est_num" value="<%=est_num%>"/>
                    </jsp:include>
                </td>
            </tr>

            <% } %>

            <tr>
                <th>사진 첨부</th>

                <td>
                    <input type="file" name="image"
                        accept="image/jpeg,image/png,image/gif,image/webp">
                </td>
            </tr>

        </table>

        <div class="write-buttons">

            <input type="submit" value="등록"
                class="write-btn">

            <input type="button" value="취소"
                class="write-btn"
                onclick="location.href='boardList.jsp?category=<%=CommunityUtilDao.url(category)%>'">

        </div>

    </form>

</div>

<%@ include file="/common/footer.jsp" %>
