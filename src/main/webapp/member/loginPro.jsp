<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
	request.setCharacterEncoding("UTF-8");
%>
<jsp:useBean id="bean" class="member.MemberBean" />
<jsp:setProperty property="*" name="bean" />

<%
	String id = request.getParameter("id");
	String passwd = request.getParameter("passwd");
	String id_remember = request.getParameter("id_remember"); // 체크 시 "on", 미체크 시 null
	
	MemberDao mdao = MemberDao.getInstance();
	MemberBean mb = mdao.memberLogin(bean); 
	
	// 1. 로그인 성공 여부 먼저 체크 (mb가 null이 아니고, 아이디/비번 일치할 때)
	if (mb != null && id != null && passwd != null 
			&& id.equals(mb.getId()) && passwd.equals(mb.getPasswd())) {
		
		String role = (mb.getRole() != null) ? mb.getRole().trim().toUpperCase() : "USER";
		
		if ("BAN".equals(role)) {
%>
			<script type="text/javascript">
				alert("정지된 계정입니다. 관리자에게 문의하세요.");
				location.href = "<%= request.getContextPath() %>/member/login.jsp";
			</script>
<%
			return;
		} else if ("OUT".equals(role)) {
%>
			<script type="text/javascript">
				alert("탈퇴 처리된 계정입니다.");
				location.href = "<%= request.getContextPath() %>/member/login.jsp";
			</script>
<%
			return;
		}
		
		// 2. 정상 계정일 때만 세션 저장
		session.setAttribute("mem_num", mb.getMem_num());
		session.setAttribute("mem_id", mb.getId());
		session.setAttribute("mem_name", mb.getName());
		session.setAttribute("mem_nickname", mb.getNickname());
		session.setAttribute("mem_role", role);
		
		// 3. 관리자 계정일 때 (아이디가 admin이거나 권한이 ADMIN인 경우)
		if ("admin".equals(mb.getId()) || "ADMIN".equals(role)) {
			response.sendRedirect(request.getContextPath() + "/admin/admin_main.jsp");
		} else {
			// 일반 회원일 때 아이디 저장 쿠키 처리
			if (id_remember != null) { 
				Cookie cookie = new Cookie("savedId", id);
				cookie.setMaxAge(60 * 60 * 24 * 7);  
				cookie.setPath("/");                
				response.addCookie(cookie);
			} else {
				Cookie cookie = new Cookie("savedId", "");
				cookie.setMaxAge(0);               
				cookie.setPath("/");
				response.addCookie(cookie);
			}
			
			response.sendRedirect(request.getContextPath() + "/product/product_main.jsp");
		}
		
	} else {
%>
		<script type="text/javascript">
			alert("아이디 또는 비밀번호가 틀렸습니다.");
			location.href = "<%= request.getContextPath() %>/member/login.jsp";
		</script>
<%
	}
%>