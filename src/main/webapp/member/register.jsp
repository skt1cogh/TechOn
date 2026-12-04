<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>TechOn - 회원가입</title>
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
nickname{
	align-content: right;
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

/* 상단 '로그인' 알약 모양 타이틀 바 */
.login-tab {
    width: 100%;
    height: 46px;
    line-height: 46px;
    background-color: #333333;
    color: #ffffff;
    text-align: center;
    font-size: 15px;
    font-weight: 600;
    border-radius: 25px;
    margin-bottom: 24px;
}

/* 아이디 / 비밀번호 입력창 */
.input-group {
    position: relative;
    margin-bottom: 10px;
}

.name-group {
    display: flex;          /* 가로로 나란히 정렬 */
    gap: 10px;              /* 이름과 닉네임 사이 여백 */
    margin-bottom: 10px;
}

.name-input {
    flex: 1;                /* width: 48% 대신 남은 공간을 50:50으로 꽉 채움 */
    min-width: 0;           /* input 기본 너비 때문에 삐져나가는 현상 방지 */
    height: 48px;
    padding: 0 14px;
    border: 1px solid #d1d5db;
    border-radius: 4px;
    font-size: 14px;
    color: #222222;
    outline: none;
    transition: border-color 0.2s;
}

.name-input::placeholder {
    color: #9ca3af;
}

.name-input:focus {
    border-color: #0b66e4;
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

.login-input::placeholder {
    color: #9ca3af;
}

.login-input:focus {
    border-color: #0b66e4;
}

/* 비밀번호 눈 모양 아이콘 */
.pw-toggle {
    position: absolute;
    right: 14px;
    top: 50%;
    transform: translateY(-50%);
    background: none;
    border: none;
    cursor: pointer;
    color: #6b7280;
    padding: 0;
    display: flex;
    align-items: center;
}

/* 아이디 저장 & 찾기 줄 */
.option-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin: 14px 0 22px;
    font-size: 13px;
}

.remember-label {
    display: flex;
    align-items: center;
    gap: 6px;
    color: #333333;
    cursor: pointer;
}

.remember-label input[type="checkbox"] {
    width: 16px;
    height: 16px;
    accent-color: #0b66e4;
    cursor: pointer;
}

.find-link {
    color: #333333;
    text-decoration: none;
}

.find-link:hover {
    text-decoration: underline;
}

/* 파란색 로그인 버튼 */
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
    transition: background-color 0.2s;
}

.btn-submit:hover {
    background-color: #0953ba;
}

/* 양옆 가로선이 있는 회원가입 안내 문구 */
.signup-divider {
    display: flex;
    align-items: center;
    text-align: center;
    color: #8c8c8c;
    font-size: 12px;
    margin: 34px 0 14px;
}

.signup-divider::after {
    content: "";
    flex: 1;
    border-bottom: 1px solid #e5e7eb;
}

.signup-divider span {
    padding: 0 12px;
}

/* 하단 흰색 테두리 회원가입 버튼 */
.btn-signup {
    width: 100%;
    height: 48px;
    background-color: #ffffff;
    color: #333333;
    border: 1px solid #d1d5db;
    border-radius: 6px;
    font-size: 14px;
    font-weight: 600;
    cursor: pointer;
    transition: background-color 0.2s;
}

.btn-signup:hover {
    background-color: #f9fafb;
}
</style>
<script>
function togglePassword() {
    const pw = document.getElementById("passwd");
    pw.type = (pw.type === "password") ? "text" : "password";
}
</script>
</head>
<body>

<div class="login-wrapper">
    <div class="logo-area">
        <a href="<%=request.getContextPath()%>/common/product_main.jsp">
            <img src="<%=request.getContextPath()%>/images/techon_dark.png" alt="TechOn">
        </a>
    </div>

    <div class="login-tab">회원가입</div>

    <form action="<%=request.getContextPath()%>/member/registerPro.jsp" method="post">
        <div class="input-group">
            <input type="text" name="id" class="login-input" placeholder="아이디" required>
        </div>

        <div class="input-group">
            <input type="password" id="passwd" name="passwd" class="login-input" placeholder="비밀번호" style="padding-right: 42px;" required>
            <button type="button" class="pw-toggle" onclick="togglePassword()" aria-label="비밀번호 보기">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                    <path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7-11-7-11-7z"/>
                    <circle cx="12" cy="12" r="3"/>
                </svg> 
            </button>
        </div>
        <div class="input-group">
            <input type="password" id="passwd2" name="passwd2" class="login-input" placeholder="비밀번호 재확인" style="padding-right: 42px;" required>
            <button type="button" class="pw-toggle" onclick="togglePassword()" aria-label="비밀번호 보기">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                    <path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7-11-7-11-7z"/>
                    <circle cx="12" cy="12" r="3"/>
                </svg> 
            </button>
        </div>
		
		 <div class="name-group">
            <input type="text" name="name" class="name-input " placeholder="이름" required>
            <input type="text" name="nickname" class="name-input " placeholder="별명" required>
        </div>
		<div class="input-group">
            <input type="text" name="phone" class="login-input" placeholder="전화 번호 (010-1234-5678)" required>
        </div> 
        <div class="input-group">
            <input type="text" name="email" class="login-input" placeholder="도로명 주소" required>
        </div>
        <div class="input-group">
            <input type="text" name="id" class="login-input" placeholder="상세주소" required>
        </div>  
		
        <input name="login" type="submit" value="회원가입" class="btn-submit"> 
    </form>
</div>


</body>
</html>