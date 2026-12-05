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
	
	session.setAttribute("mem_num", mb.getMem_num());
	session.setAttribute("mem_id", mb.getId());
	session.setAttribute("mem_name", mb.getName());
	session.setAttribute("mem_nickname", mb.getNickname());
	
	
	
	String msg, url;
		if("admin".equals(mb.getId())){
			if(mb.getId().equals(id) && mb.getPasswd().equals(passwd)){
				response.sendRedirect(request.getContextPath()+"/admin/admin_main.jsp");
			}
		}else{
			if(mb.getId().equals(id) && mb.getPasswd().equals(passwd)){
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
				response.sendRedirect(request.getContextPath()+"/product/product_main.jsp");
			}else{
				%>
			<script type="text/javascript">
				alert("아이디 또는 비밀번호가 틀렸습니다.");
				location.href="request.getContextPath()+"/member/login.jsp";
			</script>
				<%
		}
	}
	%>

