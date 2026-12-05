<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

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

/* 좌우 반반씩 차지하는 개별 탭 */
.find-tab-btn {
    flex: 1;
    border: none;
    background-color: transparent;
    color: #6b7280;
    font-size: 15px;
    font-weight: 600;
    border-radius: 25px;
    cursor: pointer;
    text-decoration: none;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.2s;
}

/* 선택된(활성화된) 탭 스타일 */
.find-tab-btn.active {
    background-color: #333333;
    color: #ffffff;
}

.input-group {
    margin-top: 7px;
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

/* 파란색 확인 버튼 */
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
</style>
<script>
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
</script>

<div class="login-wrapper">
    <div class="logo-area">
        <a href="<%=request.getContextPath()%>/common/product_main.jsp">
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
        <div class="input-group">
            <input type="text" name="email" class="login-input" placeholder="이메일 (TechOn@naver.com)" required>
        </div>
        <input type="submit" value="아이디 찾기" class="btn-submit" style="margin-top: 10px;">
    </form>

    <!-- 2. 비밀번호 찾기 폼 -->
    <form id="form-pw" action="<%=request.getContextPath()%>/member/findPwPro.jsp" method="post" style="display: none;">
        <div class="input-group">
            <input type="text" name="id" class="login-input" placeholder="아이디" required>
        </div>
        <div class="input-group">
            <input type="text" name="name" class="login-input" placeholder="이름" required>
        </div>
        <div class="input-group">
            <input type="text" name="email" class="login-input" placeholder="이메일 (TechOn@naver.com)" required>
        </div>
        <input type="submit" value="비밀번호 찾기" class="btn-submit" style="margin-top: 10px;">
    </form>
</div>