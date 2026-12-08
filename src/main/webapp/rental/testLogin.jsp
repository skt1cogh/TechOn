<%@page import="member.MemberBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%--
	[테스트용 임시 로그인] 로그인 화면 없이 렌탈 페이지를 확인하기 위한 파일
	※ 제출/발표 전에 반드시 삭제할 것
--%>
<%
	request.setCharacterEncoding("UTF-8");

	String num = request.getParameter("mem_num");

	if(num != null){ // 버튼을 눌렀을 때
		int mem_num = Integer.parseInt(num);

		RentalDao rdao = RentalDao.getInstance();
		MemberBean mb = rdao.getMember(mem_num); // DB에 있는 회원인지 확인

		if(mb == null){
%>
			<script type="text/javascript">
				alert("<%=mem_num%>번 회원이 DB에 없습니다. MEMBERS 테이블을 확인하세요.");
				location.href="testLogin.jsp";
			</script>
<%
			return;
		}

		// 팀에서 정한 세션 이름 그대로 (loginPro.jsp와 같음)
		session.setAttribute("mem_num", mb.getMem_num());
		session.setAttribute("mem_id", mb.getId());
		session.setAttribute("mem_name", mb.getName());
		session.setAttribute("mem_nickname", mb.getNickname());

		String url = "rental_main.jsp";
		if(mb.getId().equals("admin")){
			url = request.getContextPath() + "/admin/rentalList.jsp";
		}
%>
		<script type="text/javascript">
			alert("<%=mb.getId()%>(<%=mb.getName()%>)로 테스트 로그인했습니다.");
			location.href="<%=url%>";
		</script>
<%
		return;
	}

	// 로그아웃
	if(request.getParameter("logout") != null){
		session.invalidate();
%>
		<script type="text/javascript">
			alert("로그아웃했습니다.");
			location.href="testLogin.jsp";
		</script>
<%
		return;
	}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>테스트 로그인</title>
</head>
<body>
	<h2>테스트용 임시 로그인 (제출 전 삭제)</h2>
	현재 세션 : mem_num=<%=session.getAttribute("mem_num")%>, mem_id=<%=session.getAttribute("mem_id")%>
	<br><br>

	<form action="testLogin.jsp" method="post">
		회원 번호(mem_num) : <input type="text" name="mem_num" value="1" size="5">
		<input type="submit" value="이 회원으로 로그인">
	</form>
	<p>아이디가 admin인 회원 번호를 넣으면 관리자 대여 관리로 이동합니다.</p>

	<a href="testLogin.jsp?logout=1">로그아웃</a> |
	<a href="rental_main.jsp">대여 신청</a> |
	<a href="list.jsp">내 대여 내역</a> |
	<a href="<%=request.getContextPath()%>/admin/rentalList.jsp">관리자 대여 관리</a>
</body>
</html>
