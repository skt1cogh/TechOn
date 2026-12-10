<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그인 세션 확인
    Object memNumObj = session.getAttribute("mem_num");
    if (memNumObj == null) {
%>
        <script type="text/javascript">
            alert("로그인이 필요한 서비스입니다.");
            location.href = "<%= request.getContextPath() %>/member/login.jsp";
        </script>
<%
        return;
    }

    int mem_num = Integer.parseInt(String.valueOf(memNumObj));

    // 2. DB role을 'OUT'으로 변경 (소프트 삭제)
    MemberDao mdao = MemberDao.getInstance();
    int cnt = mdao.withdrawMember(mem_num);

    if (cnt > 0) {
        // 3. 세션 전체 초기화 (로그아웃)
        session.invalidate();

        // 4. 아이디 저장 쿠키도 함께 제거
        Cookie cookie = new Cookie("savedId", "");
        cookie.setMaxAge(0);
        cookie.setPath("/");
        response.addCookie(cookie);
%>
        <script type="text/javascript">
            alert("회원 탈퇴가 완료되었습니다.");
            location.href = "<%= request.getContextPath() %>/member/login.jsp";
        </script>
<%
    } else {
%>
        <script type="text/javascript">
            alert("회원 탈퇴 처리에 실패했습니다. 다시 시도해주세요.");
            history.back();
        </script>
<%
    }
%>