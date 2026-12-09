<%@page import="member.MemberBean"%>
<%@page import="community.MemberUpdateDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
%>

    <script>
        alert("로그인 후 이용해주세요.");
        location.href="<%=request.getContextPath()%>/member/login.jsp";
    </script>

<%
        return;
    }

    MemberUpdateDao dao = MemberUpdateDao.getInstance();

    MemberBean mb = dao.getMemberInfo(mem_num);

    if(mb == null){
%>

    <script>
        alert("회원정보를 찾을 수 없습니다.");
        history.back();
    </script>

<%
        return;
    }

    String csrf = CommunityUtilDao.csrf(session);
%>

<style>

.member-update-box {
    width: 650px;
    max-width: 95%;
    margin: 50px auto;
    font-family: 'Pretendard', 'Noto Sans KR', sans-serif;
}

.member-update-title {
    font-size: 26px;
    font-weight: bold;
    text-align: center;
    margin-bottom: 30px;
}

.member-update-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.member-update-table th {
    width: 25%;
    background-color: #f5f5f5;
    padding: 18px;
    font-size: 14px;
    border-bottom: 1px solid #ddd;
}

.member-update-table td {
    padding: 12px 20px;
    border-bottom: 1px solid #ddd;
}

.member-update-table input {
    width: 100%;
    height: 40px;
    padding: 0 12px;
    border: 1px solid #ccc;
    border-radius: 5px;
    font-size: 14px;
    box-sizing: border-box;
}

.member-update-table input:focus {
    outline: none;
    border-color: #3b82f6;
}

.member-update-table input[readonly] {
    background-color: #eeeeee;
    color: #777;
}

.member-update-buttons {
    text-align: center;
    margin-top: 30px;
}

.member-save-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 12px 35px;
    font-size: 14px;
    font-weight: bold;
    cursor: pointer;
}

.member-cancel-btn {
    background-color: white;
    color: black;
    border: 1px solid #ccc;
    border-radius: 5px;
    padding: 11px 35px;
    font-size: 14px;
    font-weight: bold;
    cursor: pointer;
    margin-left: 10px;
}

.member-save-btn:hover {
    background-color: #333;
}

.member-cancel-btn:hover {
    background-color: #f5f5f5;
}

.member-guide {
    font-size: 12px;
    color: #888;
    margin-top: 8px;
}

</style>

<jsp:include page="/common/community_header.jsp"/>

<div class="member-update-box">

    <div class="member-update-title">
        회원정보 수정
    </div>

    <form method="post" action="memberUpdatePro.jsp"
        onsubmit="return confirm('회원정보를 수정하시겠습니까?');">

        <input type="hidden" name="csrf" value="<%=csrf%>">

        <table class="member-update-table">

            <tr>

                <th>아이디</th>

                <td>

                    <input type="text" name="id"
                        value="<%=CommunityUtilDao.html(mb.getId())%>"
                        readonly>

                    <div class="member-guide">
                        아이디는 변경할 수 없습니다.
                    </div>

                </td>

            </tr>

            <tr>

                <th>닉네임</th>

                <td>

                    <input type="text" name="nickname"
                        value="<%=CommunityUtilDao.html(mb.getNickname())%>"
                        maxlength="30" required>

                </td>

            </tr>

            <tr>

                <th>이름</th>

                <td>

                    <input type="text" name="name"
                        value="<%=CommunityUtilDao.html(mb.getName())%>"
                        maxlength="30" required>

                </td>

            </tr>

            <tr>

                <th>전화번호</th>

                <td>

                    <input type="tel" name="phone"
                        value="<%=CommunityUtilDao.html(mb.getPhone())%>"
                        maxlength="20" required>

                </td>

            </tr>

            <tr>

                <th>이메일</th>

                <td>

                    <input type="email" name="email"
                        value="<%=CommunityUtilDao.html(mb.getEmail())%>"
                        maxlength="50" required>

                </td>

            </tr>

            <tr>

                <th>주소</th>

                <td>

                    <input type="text" name="address"
                        value="<%=CommunityUtilDao.html(mb.getAddress())%>"
                        maxlength="200" required>

                </td>

            </tr>

        </table>

        <div class="member-update-buttons">

            <input type="submit" value="수정하기"
                class="member-save-btn">

            <input type="button" value="취소"
                class="member-cancel-btn"
                onclick="location.href='mypage_main.jsp'">

        </div>

    </form>

</div>

<jsp:include page="/common/footer.jsp"/>