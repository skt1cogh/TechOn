<%@page import="community.MemberPasswordDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    response.setHeader("Cache-Control", "no-store");

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
        response.sendRedirect(request.getContextPath() + "/member/login.jsp");
        return;
    }

    if(!CommunityUtilDao.validToken(session, request.getParameter("csrf"))){
        response.sendError(403);
        return;
    }

    String old_passwd = request.getParameter("old_passwd");
    String new_passwd = request.getParameter("new_passwd");
    String passwd_check = request.getParameter("passwd_check");
    String message;
    String url = "passwordForm.jsp";

    if(!MemberPasswordDao.validPassword(old_passwd)){
        message = "현재 비밀번호를 확인해주세요.";
    }else if(!MemberPasswordDao.validPassword(new_passwd) || new_passwd.length() < 4){
        message = "새 비밀번호는 4자 이상, 최대 100바이트 이내로 입력하세요.";
    }else if(!new_passwd.equals(passwd_check)){
        message = "새 비밀번호와 비밀번호 확인이 일치하지 않습니다.";
    }else if(old_passwd.equals(new_passwd)){
        message = "현재 비밀번호와 다른 비밀번호를 입력하세요.";
    }else{
        MemberPasswordDao dao = MemberPasswordDao.getInstance();
        int cnt = dao.updatePassword(mem_num, old_passwd, new_passwd);

        if(cnt == 1){
            session.invalidate();
            message = "비밀번호가 변경되었습니다. 다시 로그인해주세요.";
            url = "../member/login.jsp";
        }else if(cnt == 0){
            message = "현재 비밀번호가 일치하지 않거나 회원정보가 존재하지 않습니다.";
        }else{
            message = "비밀번호 변경에 실패했습니다.";
        }
    }
%>
<script type="text/javascript">
    alert("<%=message%>");
    location.replace("<%=url%>");
</script>
