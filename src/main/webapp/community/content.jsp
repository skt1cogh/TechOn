<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.BoardCommentBean"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int board_num = CommunityUtilDao.positiveInt(
        request.getParameter("board_num"));

    int mem_num = CommunityUtilDao.memberNum(session);

    CommunityDao dao = CommunityDao.getInstance();

    CommunityBean cb = dao.getArticle(board_num, mem_num);

    if(cb == null){
%>

    <script>
        alert("존재하지 않는 게시글입니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    if("정상".equals(cb.getBoard_status())){
        dao.increaseViewCount(board_num);
    }

    cb = dao.getArticle(board_num, mem_num);

    if(cb == null){
        response.sendRedirect("boardList.jsp");
        return;
    }

    // 이미지 파일명 목록 조회
    ArrayList<String> images =
        dao.getImageNames(board_num);

    ArrayList<BoardCommentBean> comments =
        dao.getComments(board_num);

    boolean owner = mem_num > 0
        && mem_num == cb.getMem_num();

    boolean admin = dao.isAdmin(mem_num);

    boolean moderated =
        !"정상".equals(cb.getBoard_status());

    boolean liked = false;

    if(mem_num > 0){
        liked = dao.hasLiked(board_num, mem_num);
    }

    String csrf = CommunityUtilDao.csrf(session);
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
}

.content-image {
    padding: 10px;
}

.content-image img {
    max-width: 100%;
    height: auto;
    margin-bottom: 15px;
    display: block;
}

.like-box {
    text-align: center;
    padding: 30px;
    border-bottom: 1px solid #ddd;
}

.like-btn {
    padding: 12px 25px;
    background-color: white;
    color: black;
    border: 1px solid #ccc;
    border-radius: 8px;
    cursor: pointer;
}

.like-active {
    background-color: #2563eb;
    color: white;
    border: 1px solid #2563eb;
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

.content-buttons form {
    display: inline-block;
    margin: 0;
}

.comment-box {
    margin-top: 40px;
}

.comment-title {
    font-size: 20px;
    font-weight: bold;
    padding-bottom: 15px;
    border-bottom: 2px solid black;
}

.comment-item {
    padding: 15px 10px;
    border-bottom: 1px solid #ddd;
}

.comment-writer {
    font-size: 14px;
    font-weight: bold;
}

.comment-date {
    font-size: 12px;
    color: #888;
    margin-left: 15px;
}

.comment-content {
    margin-top: 10px;
    line-height: 1.6;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
}


.comment-delete-form {
    float: right;
    margin: 0;
}

.comment-delete-btn {
    background-color: white;
    color: #b91c1c;
    border: 1px solid #ddd;
    border-radius: 4px;
    padding: 4px 10px;
    font-size: 12px;
    cursor: pointer;
}

.comment-delete-btn:hover {
    background-color: #fef2f2;
}

.comment-edit-btn {
    float: right;
    margin-right: 6px;
    background-color: white;
    color: #2563eb;
    border: 1px solid #ddd;
    border-radius: 4px;
    padding: 4px 10px;
    font-size: 12px;
    cursor: pointer;
}

.comment-edit-btn:hover {
    background-color: #eff6ff;
}

.comment-edit-form {
    clear: both;
    margin-top: 12px;
    text-align: right;
}

.comment-edit-form[hidden], .comment-content[hidden] {
    display: none;
}

.comment-edit-form textarea {
    width: 100%;
    height: 100px;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    box-sizing: border-box;
    resize: vertical;
    margin-bottom: 10px;
}

.comment-content {
    clear: both;
}

.comment-form {
    margin-top: 20px;
    text-align: right;
}

.comment-form textarea {
    width: 100%;
    height: 100px;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    box-sizing: border-box;
    resize: vertical;
    margin-bottom: 10px;
}

.report-box {
    display: none;
    margin-top: 20px;
    padding: 20px;
    border: 1px solid #ddd;
    border-radius: 5px;
    background-color: #fafafa;
}

.report-box select {
    width: 200px;
    height: 35px;
    margin-bottom: 15px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.report-box textarea {
    width: 100%;
    height: 100px;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    box-sizing: border-box;
    margin-bottom: 10px;
}

</style>

<script type="text/javascript">

    function loginCheck(){

        alert("로그인 후 이용 가능합니다.");
    }

    function reportOpen(){

        var reportBox =
            document.getElementById("reportBox");

        if(reportBox.style.display == "block"){

            reportBox.style.display = "none";

        }else{

            reportBox.style.display = "block";
        }
    }

    function reportCheck(){

        if(document.reportForm.reason.value == ""){

            alert("신고 사유를 선택하세요.");

            return false;
        }

        return confirm("해당 게시글을 신고하시겠습니까?");
    }

    function commentCheck(){

        if(document.commentForm.content.value.trim() == ""){

            alert("댓글 내용을 입력하세요.");

            document.commentForm.content.focus();

            return false;
        }

        return true;
    }

    function commentEditOpen(comment_num){

        var form = document.getElementById("commentEditForm-" + comment_num);
        var body = document.getElementById("commentBody-" + comment_num);

        form.hidden = false;
        body.hidden = true;
        form.elements["content"].focus();
    }

    function commentEditCancel(comment_num){

        var form = document.getElementById("commentEditForm-" + comment_num);
        var body = document.getElementById("commentBody-" + comment_num);

        form.reset();
        form.hidden = true;
        body.hidden = false;
    }

    function commentEditCheck(form){

        var value = form.elements["content"].value;

        if(value.trim() == ""){
            alert("댓글 내용을 입력하세요.");
            form.elements["content"].focus();
            return false;
        }

        if(new TextEncoder().encode(value).length > 1000){
            alert("댓글은 1000바이트 이내로 입력하세요.");
            form.elements["content"].focus();
            return false;
        }

        return true;
    }

</script>

<%@ include file="/common/community_header.jsp" %>

<div class="content-box">

    <!-- 차단 및 삭제 게시글 관리자 열람 -->

    <% if(moderated){ %>

        <div style="padding:15px; color:#b45309;
            background:#fff7ed; font-weight:bold;">

            <%=CommunityUtilDao.html(cb.getBoard_status())%>
            처리된 게시글입니다. (관리자 열람용)

            <a href="reportList.jsp"
                style="margin-left:15px; color:#2563eb;">

                신고 목록

            </a>

        </div>

    <% } %>

    <!-- 게시글 제목 -->

    <div class="content-title">

        <%=CommunityUtilDao.html(cb.getTitle())%>

    </div>

    <!-- 게시글 정보 -->

    <div class="content-info">

        <span>

            작성자 : <%=CommunityUtilDao.html(cb.getNickname())%>

        </span>

        <span>

            작성일 : <%=cb.getReg_date()%>

        </span>

        <span>

            조회수 : <%=cb.getView_count()%>

        </span>

        <span>

            좋아요 : <%=cb.getLike_count()%>

        </span>

    </div>

    <!-- 게시글 내용 -->

    <div class="content-body"><%=CommunityUtilDao.html(cb.getContent())%></div>

    <!-- 첨부 이미지 출력 -->

    <div class="content-image">

        <%
            if(images != null){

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

                    String imageUrl = request.getContextPath()
                        + "/images/"
                        + CommunityUtilDao.url(image_name)
                            .replace("+", "%20");

                    System.out.println("이미지 파일명 : " + image_name);

                    System.out.println("이미지 URL : " + imageUrl);

                    System.out.println("이미지 실제 경로 : "
                        + application.getRealPath(
                            "/images/" + image_name));
        %>

            <img src="<%=CommunityUtilDao.html(imageUrl)%>"
                alt="첨부 사진"
                onerror="this.style.display='none';
                this.nextElementSibling.style.display='block';">

            <span style="display:none; color:red;">

                이미지 파일을 불러올 수 없습니다.
                (<%=CommunityUtilDao.html(image_name)%>)

            </span>

        <%
                }
            }
        %>

    </div>

    <!-- 공유된 견적서 출력 -->

    <% if(cb.getEst_num() != null){ %>

        <jsp:include page="/estimate/estimateBox.jsp">

            <jsp:param name="est_num"
                value="<%=cb.getEst_num()%>"/>

        </jsp:include>

    <% } %>

    <% if(!moderated){ %>

    <!-- 좋아요 -->

    <div class="like-box">

        <% if(mem_num == 0){ %>

            <input type="button"
                value="좋아요 (<%=cb.getLike_count()%>)"
                class="like-btn"
                onclick="loginCheck()">

        <% }else{ %>

            <form method="post" action="likePro.jsp">

                <input type="hidden" name="board_num"
                    value="<%=board_num%>">

                <input type="hidden" name="csrf"
                    value="<%=csrf%>">

                <input type="submit"
                    value="<%=liked ? "좋아요 취소" : "좋아요"%> (<%=cb.getLike_count()%>)"
                    class="like-btn <%=liked ? "like-active" : ""%>">

            </form>

        <% } %>

    </div>

    <!-- 수정, 삭제, 신고, 목록 -->

    <div class="content-buttons">

        <% if(owner){ %>

            <input type="button" value="수정"
                class="content-btn"
                onclick="location.href='updateForm.jsp?board_num=<%=board_num%>'">

        <% } %>

        <% if(owner || admin){ %>

            <form method="post" action="deletePro.jsp"
                onsubmit="return confirm('게시글을 삭제하시겠습니까?')">

                <input type="hidden" name="board_num"
                    value="<%=board_num%>">

                <input type="hidden" name="csrf"
                    value="<%=csrf%>">

                <input type="submit" value="삭제"
                    class="content-btn">

            </form>

        <% } %>

        <% if(!owner && !admin && mem_num > 0){ %>

            <input type="button" value="신고"
                class="content-btn"
                onclick="reportOpen()">

        <% }else if(mem_num == 0){ %>

            <input type="button" value="신고"
                class="content-btn"
                onclick="loginCheck()">

        <% } %>

        <input type="button" value="목록"
            class="content-btn"
            onclick="location.href='boardList.jsp?category=<%=CommunityUtilDao.url(cb.getCategory())%>'">

    </div>

    <!-- 게시글 신고 -->

    <% if(mem_num > 0 && !owner && !admin){ %>

    <div class="report-box" id="reportBox">

        <h3>게시글 신고</h3>

        <form name="reportForm" method="post"
            action="reportPro.jsp"
            onsubmit="return reportCheck()">

            <input type="hidden" name="board_num"
                value="<%=board_num%>">

            <input type="hidden" name="csrf"
                value="<%=csrf%>">

            <select name="reason">

                <option value="">신고 사유 선택</option>

                <option value="욕설">욕설</option>

                <option value="광고 및 홍보">
                    광고 및 홍보
                </option>

                <option value="도배">도배</option>

                <option value="허위 정보">허위 정보</option>

                <option value="기타">기타</option>

            </select>

            <textarea name="content" maxlength="1000"
                placeholder="상세 신고 내용을 입력하세요"></textarea>

            <div align="right">

                <input type="submit" value="신고 접수"
                    class="content-btn">

                <input type="button" value="취소"
                    class="content-btn"
                    onclick="reportOpen()">

            </div>

        </form>

    </div>

    <% } %>

    <% } %>

    <!-- 댓글 목록 -->

    <div class="comment-box" id="comments">

        <div class="comment-title">

            댓글 (<%=comments.size()%>)

        </div>

        <%
            if(comments.size() == 0){
        %>

            <div class="comment-item">

                등록된 댓글이 없습니다.

            </div>

        <%
            }else{

                for(BoardCommentBean bcb : comments){
        %>

            <div class="comment-item" id="comment-<%=bcb.getComment_num()%>">

                <span class="comment-writer">

                    <%=CommunityUtilDao.html(
                        bcb.getNickname())%>

                </span>

                <span class="comment-date">

                    <%=bcb.getReg_date()%>

                </span>

                <% if(!moderated && mem_num > 0
                    && (mem_num == bcb.getMem_num() || admin)){ %>

                    <form method="post" action="commentDeletePro.jsp"
                        class="comment-delete-form"
                        onsubmit="return confirm('댓글을 삭제하시겠습니까?');">

                        <input type="hidden" name="board_num"
                            value="<%=board_num%>">

                        <input type="hidden" name="comment_num"
                            value="<%=bcb.getComment_num()%>">

                        <input type="hidden" name="csrf"
                            value="<%=CommunityUtilDao.html(csrf)%>">

                        <input type="submit" value="삭제"
                            class="comment-delete-btn">

                    </form>

                <% } %>

                <% if(!moderated && mem_num > 0
                    && mem_num == bcb.getMem_num()){ %>

                    <input type="button" value="수정"
                        class="comment-edit-btn"
                        onclick="commentEditOpen(<%=bcb.getComment_num()%>)">

                <% } %>

                <div class="comment-content" id="commentBody-<%=bcb.getComment_num()%>"><%=CommunityUtilDao.html(bcb.getContent())%></div>

                <% if(!moderated && mem_num > 0
                    && mem_num == bcb.getMem_num()){ %>

                    <form method="post" action="commentUpdatePro.jsp"
                        class="comment-edit-form"
                        id="commentEditForm-<%=bcb.getComment_num()%>"
                        onsubmit="return commentEditCheck(this);" hidden>

                        <input type="hidden" name="board_num"
                            value="<%=board_num%>">

                        <input type="hidden" name="comment_num"
                            value="<%=bcb.getComment_num()%>">

                        <input type="hidden" name="csrf"
                            value="<%=CommunityUtilDao.html(csrf)%>">

                        <textarea name="content" maxlength="1000" aria-label="댓글 수정 내용"><%=CommunityUtilDao.html(bcb.getContent())%></textarea>

                        <input type="submit" value="수정 완료"
                            class="content-btn">

                        <input type="button" value="취소"
                            class="content-btn"
                            onclick="commentEditCancel(<%=bcb.getComment_num()%>)">

                    </form>

                <% } %>

            </div>

        <%
                }
            }
        %>

        <!-- 댓글 작성 -->

        <% if(!moderated){ %>

        <div class="comment-form">

            <% if(mem_num == 0){ %>

                <textarea
                    placeholder="로그인 후 댓글을 작성할 수 있습니다."
                    readonly
                    onclick="loginCheck()"></textarea>

                <input type="button" value="댓글 등록"
                    class="content-btn"
                    onclick="loginCheck()">

            <% }else{ %>

                <form name="commentForm" method="post"
                    action="commentPro.jsp"
                    onsubmit="return commentCheck()">

                    <input type="hidden" name="board_num"
                        value="<%=board_num%>">

                    <input type="hidden" name="csrf"
                        value="<%=csrf%>">

                    <textarea name="content"
                        maxlength="1000"
                        placeholder="댓글을 입력하세요"></textarea>

                    <input type="submit" value="댓글 등록"
                        class="content-btn">

                </form>

            <% } %>

        </div>

        <% } %>

    </div>

</div>

<%@ include file="/common/footer.jsp" %>