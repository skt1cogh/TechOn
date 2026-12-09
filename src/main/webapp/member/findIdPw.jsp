<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>TechOn - 아이디/비번 찾기</title>
<style>
* {
    box-sizing: border-box;
    font-family: 'Pretendard', 'Noto Sans KR', '맑은 고딕', 'Malgun Gothic', sans-serif;
} 

body {
    margin: 0;
    background-color: #ffffff;
    color: #222222;
}

.login-wrapper {
    width: 400px;
    margin: 70px auto 80px;
}

.logo-area {
    text-align: center;
    margin-bottom: 32px;
}

.logo-area img {
    width: 170px;
    height: auto;
}

.find-tab-group {
    display: flex;
    width: 100%;
    height: 46px;
    background-color: #f3f4f6;
    border-radius: 25px;
    margin-bottom: 24px;
}

.find-tab-btn {
    flex: 1;
    border: none;
    background-color: transparent;
    color: #6b7280;
    font-size: 15px;
    font-weight: 600;
    border-radius: 25px;
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.2s;
}

.find-tab-btn.active {
    background-color: #333333;
    color: #ffffff;
}

.input-group {
    margin-top: 8px;
}

.auth-row {
    display: flex;
    gap: 8px;
    margin-top: 8px;
}

.login-input {
    width: 100%;
    height: 48px;
    padding: 0 14px;
    border: 1px solid #d1d5db;
    border-radius: 4px;
    font-size: 14px;
    color: #222222;
    outline: none;
    transition: border-color 0.2s;
}

.auth-row .login-input {
    flex: 1;
    min-width: 0;
}

.login-input::placeholder {
    color: #9ca3af;
}

.login-input:focus {
    border-color: #0b66e4;
}

.btn-auth {
    width: 115px;
    height: 48px;
    background-color: #333333;
    color: #ffffff;
    border: none;
    border-radius: 4px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
    flex-shrink: 0;
}

.btn-auth.verify {
    background-color: #4b5563;
}

.btn-submit {
    width: 100%;
    height: 50px;
    background-color: #0b66e4;
    color: #ffffff;
    border: none;
    border-radius: 6px;
    font-size: 15px;
    font-weight: 700;
    cursor: pointer;
    margin-top: 14px;
    transition: background-color 0.2s;
}

.btn-submit:hover {
    background-color: #0953ba;
}
</style>
<script type="text/javascript" src="<%=request.getContextPath()%>/js/jquery.js"></script>
<script>
var isIdVerified = false;
var isPwVerified = false;

function switchTab(type) {
    const tabId = document.getElementById("tab-id");
    const tabPw = document.getElementById("tab-pw");
    const formId = document.getElementById("form-id");
    const formPw = document.getElementById("form-pw");

    if (type === "id") {
        tabId.classList.add("active");
        tabPw.classList.remove("active");
        formId.style.display = "block";
        formPw.style.display = "none";
    } else {
        tabPw.classList.add("active");
        tabId.classList.remove("active");
        formPw.style.display = "block";
        formId.style.display = "none";
    }
}

// 인증번호 메일 발송 (type: 'id' 또는 'pw')
function sendMail(type) {
    var emailVal = $.trim($('#' + type + '_email').val());
    if (emailVal === "") {
        alert("이메일을 먼저 입력해주세요.");
        $('#' + type + '_email').focus();
        return;
    }

    alert("인증번호를 발송 중입니다. 잠시만 기다려주세요.");

    $.ajax({
        url: "sendAuthMail.jsp",
        type: "post",
        data: { email: emailVal },
        success: function(res) {
            if ($.trim(res) === "OK") {
                alert("입력하신 구글 메일로 인증번호 6자리가 발송되었습니다.");
                $('#' + type + '_code').focus();
            } else {
                alert("메일 발송에 실패했습니다. 이메일 주소와 서버 설정을 확인해주세요.");
            }
        }
    });
}

// 인증번호 일치 확인
function verifyCode(type) {
    var codeVal = $.trim($('#' + type + '_code').val());
    if (codeVal === "") {
        alert("인증번호 6자리를 입력해주세요.");
        return;
    }

    $.ajax({
        url: "verifyAuthCode.jsp",
        type: "post",
        data: { code: codeVal },
        success: function(res) {
            if ($.trim(res) === "OK") {
                alert("이메일 인증이 완료되었습니다.");
                $('#' + type + '_email').prop('readonly', true).css('background-color', '#f3f4f6');
                $('#' + type + '_code').prop('readonly', true).css('background-color', '#f3f4f6');
                if (type === 'id') isIdVerified = true;
                else isPwVerified = true;
            } else {
                alert("인증번호가 일치하지 않거나 만료되었습니다.");
            }
        }
    });
}

$(function() {
    $('#form-id').submit(function() {
        if (!isIdVerified) {
            alert("이메일 인증을 먼저 완료해주세요.");
            return false;
        }
    });

    $('#form-pw').submit(function() {
        if (!isPwVerified) {
            alert("이메일 인증을 먼저 완료해주세요.");
            return false;
        }
    });
});
</script>
</head>
<body>

<div class="login-wrapper">
    <div class="logo-area">
        <a href="<%=request.getContextPath()%>/product/product_main.jsp">
            <img src="<%=request.getContextPath()%>/images/techon_dark.png" alt="TechOn"> 
        </a> 
    </div>

    <div class="find-tab-group">
        <button type="button" id="tab-id" class="find-tab-btn active" onclick="switchTab('id')">아이디 찾기</button>
        <button type="button" id="tab-pw" class="find-tab-btn" onclick="switchTab('pw')">비밀번호 찾기</button>
    </div>

    <!-- 1. 아이디 찾기 폼 -->
    <form id="form-id" action="<%=request.getContextPath()%>/member/findIdPro.jsp" method="post">
        <div class="input-group">
            <input type="text" name="name" class="login-input" placeholder="이름" required>
        </div>
        <div class="auth-row">
            <input type="text" id="id_email" name="email" class="login-input" placeholder="이메일 (TechOn@gmail.com)" required>
            <button type="button" class="btn-auth" onclick="sendMail('id')">인증번호 발송</button>
        </div>
        <div class="auth-row">
            <input type="text" id="id_code" class="login-input" placeholder="인증번호 6자리" maxlength="6">
            <button type="button" class="btn-auth verify" onclick="verifyCode('id')">인증확인</button>
        </div>
        <input type="submit" value="아이디 찾기" class="btn-submit">
    </form>

    <!-- 2. 비밀번호 찾기 폼 -->
    <form id="form-pw" action="<%=request.getContextPath()%>/member/findPwPro.jsp" method="post" style="display: none;">
        <div class="input-group">
            <input type="text" name="id" class="login-input" placeholder="아이디" required>
        </div>
        <div class="input-group">
            <input type="text" name="name" class="login-input" placeholder="이름" required>
        </div>
        <div class="auth-row">
            <input type="text" id="pw_email" name="email" class="login-input" placeholder="이메일 (TechOn@gmail.com)" required>
            <button type="button" class="btn-auth" onclick="sendMail('pw')">인증번호 발송</button>
        </div>
        <div class="auth-row">
            <input type="text" id="pw_code" class="login-input" placeholder="인증번호 6자리" maxlength="6">
            <button type="button" class="btn-auth verify" onclick="verifyCode('pw')">인증확인</button>
        </div>
        <input type="submit" value="비밀번호 찾기" class="btn-submit">
    </form>
</div>

</body>
</html>