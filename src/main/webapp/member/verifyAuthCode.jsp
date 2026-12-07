<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String inputCode = request.getParameter("code");
    String savedCode = (String)session.getAttribute("authCode");

    if (savedCode != null && savedCode.equals(inputCode)) {
        session.removeAttribute("authCode");
        out.print("OK");
    } else {
        out.print("FAIL");
    }
%>