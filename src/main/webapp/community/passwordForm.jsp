<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control", "no-store");

    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
        response.sendRedirect(request.getContextPath() + "/member/login.jsp");
        return;
    }

    String csrf = CommunityUtilDao.csrf(session);
%>

<style>
.password-layout {
    width: 1200px;
    max-width: 95%;
    margin: 40px auto;
    display: flex;
    align-items: flex-start;
    gap: 40px;
    font-family: 'Pretendard', 'Noto Sans KR', sans-serif;
}
.password-main {
    flex: 1;
    min-width: 0;
}
.password-title {
    font-size: 24px;
    font-weight: bold;
    margin: 0 0 25px;
}
.password-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}
.password-table th {
    width: 26%;
    background-color: #f5f5f5;
    padding: 18px 12px;
    font-size: 14px;
    border-bottom: 1px solid #ddd;
}
.password-table td {
    padding: 15px 20px;
    border-bottom: 1px solid #ddd;
}
.password-table input {
    width: 100%;
    max-width: 440px;
    height: 40px;
    padding: 0 12px;
    border: 1px solid #ccc;
    border-radius: 5px;
    box-sizing: border-box;
}
.password-guide {
    margin-top: 8px;
    font-size: 13px;
    color: #666;
}
.password-buttons {
    text-align: center;
    margin-top: 30px;
}
.password-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 12px 25px;
    cursor: pointer;
    margin: 0 5px;
}
@media (max-width: 750px) {
    .password-layout { flex-direction: column; gap: 20px; }
    .password-main { width: 100%; }
}
</style>

<script type="text/javascript">
    function passwordCheck(){
        var f = document.getElementById("passwordForm");

        if(f.old_passwd.value.trim() == ""){
            alert("현재 비밀번호를 입력하세요.");
            f.old_passwd.focus();
            return false;
        }
        if(f.new_passwd.value.trim() == "" || f.new_passwd.value.length < 4){
            alert("새 비밀번호는 4자 이상 입력하세요.");
            f.new_passwd.focus();
            return false;
        }
        if(f.old_passwd.value === f.new_passwd.value){
            alert("현재 비밀번호와 다른 비밀번호를 입력하세요.");
            f.new_passwd.focus();
            return false;
        }
        if(f.new_passwd.value !== f.passwd_check.value){
            alert("새 비밀번호와 비밀번호 확인이 일치하지 않습니다.");
            f.passwd_check.focus();
            return false;
        }
        return confirm("비밀번호를 변경하시겠습니까? 변경 후 다시 로그인해야 합니다.");
    }
</script>

<jsp:include page="/common/community_header.jsp"/>

<div class="password-layout">
    <jsp:include page="mypage_left.jsp"/>

    <div class="password-main">
        <h2 class="password-title">비밀번호 변경</h2>

        <form id="passwordForm" method="post" action="passwordPro.jsp"
            onsubmit="return passwordCheck()">

            <input type="hidden" name="csrf" value="<%=CommunityUtilDao.html(csrf)%>">

            <table class="password-table">
                <tr>
                    <th><label for="old_passwd">현재 비밀번호</label></th>
                    <td>
                        <input type="password" id="old_passwd" name="old_passwd"
                            maxlength="100" autocomplete="current-password" required>
                    </td>
                </tr>
                <tr>
                    <th><label for="new_passwd">새 비밀번호</label></th>
                    <td>
                        <input type="password" id="new_passwd" name="new_passwd"
                            minlength="4" maxlength="100" autocomplete="new-password" required>
                        <div class="password-guide">4자 이상, 최대 100바이트 이내로 입력하세요.</div>
                    </td>
                </tr>
                <tr>
                    <th><label for="passwd_check">새 비밀번호 확인</label></th>
                    <td>
                        <input type="password" id="passwd_check" name="passwd_check"
                            minlength="4" maxlength="100" autocomplete="new-password" required>
                    </td>
                </tr>
            </table>

            <div class="password-buttons">
                <input type="submit" value="비밀번호 변경" class="password-btn">
                <input type="button" value="취소" class="password-btn"
                    onclick="location.href='mypage_main.jsp'">
            </div>
        </form>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
