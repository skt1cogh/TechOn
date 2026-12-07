<%@ page language="java" contentType="text/plain; charset=UTF-8"
    pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>

<%@ page import="java.util.Properties"%>
<%@ page import="java.security.SecureRandom"%>
<%@ page import="javax.mail.Session"%>
<%@ page import="javax.mail.Authenticator"%>
<%@ page import="javax.mail.PasswordAuthentication"%>
<%@ page import="javax.mail.Message"%>
<%@ page import="javax.mail.Transport"%>
<%@ page import="javax.mail.internet.MimeMessage"%>
<%@ page import="javax.mail.internet.InternetAddress"%>

<%
    request.setCharacterEncoding("UTF-8");

    String toEmail = request.getParameter("email");

    if(toEmail == null || toEmail.trim().equals("")){
        out.print("FAIL");
        return;
    }

    String user = System.getenv("MAIL_USER");
    String password = System.getenv("MAIL_PASSWORD");

    if(user == null || password == null){
        out.print("FAIL");
        return;
    }

    SecureRandom random = new SecureRandom();
    String authCode = String.valueOf(random.nextInt(900000) + 100000);

    Properties prop = new Properties();

    prop.put("mail.smtp.host", "smtp.gmail.com");
    prop.put("mail.smtp.port", "587");
    prop.put("mail.smtp.auth", "true");
    prop.put("mail.smtp.starttls.enable", "true");
    prop.put("mail.smtp.starttls.required", "true");
    prop.put("mail.smtp.ssl.protocols", "TLSv1.2");
    prop.put("mail.smtp.ssl.trust", "smtp.gmail.com");

    try {
        Session mailSession = Session.getInstance(prop, new Authenticator(){
            protected PasswordAuthentication getPasswordAuthentication(){
                return new PasswordAuthentication(user, password);
            }
        });

        MimeMessage message = new MimeMessage(mailSession);

        message.setFrom(new InternetAddress(user, "TechOn 관리자", "UTF-8"));

        message.addRecipient(Message.RecipientType.TO,
                new InternetAddress(toEmail, true));

        message.setSubject("[TechOn] 본인확인 인증번호 안내", "UTF-8");

        message.setText("안녕하세요, TechOn입니다.\n"
                + "요청하신 인증번호는 [" + authCode + "] 입니다.\n"
                + "3분 이내에 입력해주세요.", "UTF-8");

        Transport.send(message);

        session.setAttribute("authCode", authCode);
        session.setAttribute("authEmail", toEmail);
        session.setAttribute("authCodeExpires",
                System.currentTimeMillis() + 180000L);

        out.print("OK");

    } catch(Exception e){
        e.printStackTrace();
        out.print("FAIL");
    }
%>