<%@page import="member.MemberDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@page import="javax.servlet.http.Cookie"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    response.setHeader("Cache-Control", "no-store");

    // 로그인 세션 확인
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
%>

    <script>
        alert("로그인이 필요한 서비스입니다.");
        location.href="<%=request.getContextPath()%>/member/login.jsp";
    </script>

<%
        return;
    }

    // 예 버튼을 눌렀을 경우에만 탈퇴 처리
    if("POST".equals(request.getMethod())){

        String confirm = request.getParameter("confirm");
        String csrf = request.getParameter("csrf");

        if(!CommunityUtilDao.validToken(session, csrf)){
            response.sendError(403);
            return;
        }

        if(!"yes".equals(confirm)){

            response.sendRedirect("mypage_main.jsp");
            return;
        }

        MemberDao mdao = MemberDao.getInstance();

        int cnt = mdao.withdrawMember(mem_num);

        if(cnt > 0){

            // 로그인 세션 초기화
            session.invalidate();

            // 아이디 저장 쿠키 삭제
            Cookie cookie = new Cookie("savedId", "");

            cookie.setMaxAge(0);
            cookie.setPath("/");

            response.addCookie(cookie);
%>

        <script>
            alert("회원탈퇴가 완료되었습니다.");

            location.replace(
                "<%=request.getContextPath()%>/member/login.jsp");
        </script>

<%
            return;

        }else{
%>

        <script>
            alert("회원탈퇴 처리에 실패했습니다.");

            location.replace("memberDeleteForm.jsp");
        </script>

<%
            return;
        }
    }

    if(!"GET".equals(request.getMethod())){
        response.sendError(405);
        return;
    }
%>

<style>

.withdraw-box {
    width: 600px;
    max-width: 90%;
    margin: 100px auto;
    padding: 40px 20px;
    border: 1px solid #ddd;
    border-radius: 10px;
    text-align: center;
    box-sizing: border-box;
}

.withdraw-title {
    font-size: 28px;
    font-weight: bold;
    margin-bottom: 30px;
}

.withdraw-message {
    font-size: 20px;
    font-weight: bold;
    margin-bottom: 20px;
}

.withdraw-info {
    font-size: 14px;
    color: #888;
    line-height: 1.8;
    margin-bottom: 35px;
}

.withdraw-buttons {
    display: flex;
    justify-content: center;
    gap: 15px;
}

.withdraw-yes {
    width: 100px;
    height: 40px;
    background-color: #dc2626;
    color: white;
    border: none;
    border-radius: 5px;
    font-size: 16px;
    cursor: pointer;
}

.withdraw-no {
    width: 100px;
    height: 40px;
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    font-size: 16px;
    cursor: pointer;
}

.withdraw-yes:hover {
    background-color: #b91c1c;
}

.withdraw-no:hover {
    background-color: #333;
}

</style>

<%@ include file="/common/community_header.jsp" %>

<div class="withdraw-box">

    <div class="withdraw-title">

        회원탈퇴

    </div>

    <div class="withdraw-message">

        정말로 회원탈퇴를 하시겠습니까?

    </div>

    <div class="withdraw-info">

        회원탈퇴 후에는 해당 계정으로<br>
        서비스를 이용할 수 없습니다.<br><br>

        신중하게 선택해주세요.

    </div>

    <form method="post" action="memberDeleteForm.jsp">

        <input type="hidden" name="csrf"
            value="<%=CommunityUtilDao.html(
                CommunityUtilDao.csrf(session))%>">

        <div class="withdraw-buttons">

            <button type="submit"
                name="confirm"
                value="yes"
                class="withdraw-yes">

                예

            </button>

            <input type="button"
                value="아니오"
                class="withdraw-no"
                onclick="location.href='mypage_main.jsp'">

        </div>

    </form>

</div>

<%@ include file="/common/footer.jsp" %>