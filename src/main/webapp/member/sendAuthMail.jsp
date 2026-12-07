<%@ page import="java.util.*, javax.mail.*, javax.mail.internet.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    String toEmail = request.getParameter("email");

    // 1. 6자리 랜덤 인증번호 생성 및 세션 저장
    int authNum = (int)(Math.random() * 899999) + 100000;
    String authCode = String.valueOf(authNum);
    session.setAttribute("authCode", authCode);
    session.setMaxInactiveInterval(180); // 유효시간 3분(180초)

    // 2. 발신자 구글 계정 및 16자리 앱 비밀번호 입력
    final String user = "skt1cogh@gmail.com";
    final String password = "ngkphqnypusmhgxa"; // 띄어쓰기 없이 입력

    Properties prop = new Properties();
    prop.put("mail.smtp.host", "smtp.gmail.com");
    prop.put("mail.smtp.port", "587");
    prop.put("mail.smtp.auth", "true");
    prop.put("mail.smtp.starttls.enable", "true");
    prop.put("mail.smtp.ssl.protocols", "TLSv1.2");
    prop.put("mail.smtp.ssl.trust", "smtp.gmail.com");

    try {
        Session mailSession = Session.getInstance(prop, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, password);
            } 
        }); 
 
        MimeMessage message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(user, "TechOn 관리자", "UTF-8"));
        message.addRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
        message.setSubject("[TechOn] 본인확인 인증번호 안내", "UTF-8");
        message.setText("안녕하세요, TechOn입니다.\n요청하신 인증번호는 [" + authCode + "] 입니다.\n3분 이내에 입력해주세요.", "UTF-8");

        Transport.send(message);
        out.print("OK");
    } catch (Exception e) {
        e.printStackTrace();
        out.print("FAIL");
    }
%>