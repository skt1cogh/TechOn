<%@page import="member.MemberBean"%>
<%@page import="community.MemberUpdateDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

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

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    String csrf = request.getParameter("csrf");

    if(!CommunityUtilDao.validToken(session, csrf)){
%>

    <script>
        alert("잘못된 요청입니다.");
        history.back();
    </script>

<%
        return;
    }

    String nickname = request.getParameter("nickname");
    String name = request.getParameter("name");
    String phone = request.getParameter("phone");
    String email = request.getParameter("email");
    String address = request.getParameter("address");

    String message = "";

    if(!CommunityUtilDao.validText(nickname, 30)){

        message = "닉네임을 확인해주세요.";

    }else if(!CommunityUtilDao.validText(name, 30)){

        message = "이름을 확인해주세요.";

    }else if(!CommunityUtilDao.validText(phone, 20)){

        message = "전화번호를 확인해주세요.";

    }else if(!CommunityUtilDao.validText(email, 50)){

        message = "이메일을 확인해주세요.";

    }else if(!email.trim().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")){

        message = "이메일 형식이 올바르지 않습니다.";

    }else if(!CommunityUtilDao.validText(address, 200)){

        message = "주소를 확인해주세요.";
    }

    if(!message.isEmpty()){
%>

    <script>
        alert("<%=message%>");
        history.back();
    </script>

<%
        return;
    }

    MemberBean mb = new MemberBean();

    mb.setMem_num(mem_num);
    mb.setNickname(nickname.trim());
    mb.setName(name.trim());
    mb.setPhone(phone.trim());
    mb.setEmail(email.trim());
    mb.setAddress(address.trim());

    MemberUpdateDao dao = MemberUpdateDao.getInstance();

    int cnt = dao.updateMember(mb);

    if(cnt > 0){

        // 수정된 회원정보를 세션에도 반영
        session.setAttribute("mem_nickname", mb.getNickname());
        session.setAttribute("mem_name", mb.getName());
%>

    <script>
        alert("회원정보가 수정되었습니다.");
        location.href="mypage_main.jsp";
    </script>

<%
    }else{
%>

    <script>
        alert("회원정보 수정에 실패했습니다. 입력값 및 중복 여부를 확인해주세요.");
        history.back();
    </script>

<%
    }
%>