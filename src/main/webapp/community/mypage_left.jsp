<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<style>

.mypage-left {
    width: 220px;
    flex-shrink: 0;
    border: 1px solid #ddd;
    border-radius: 8px;
    overflow: hidden;
}

.left-main-title {
    font-size: 23px;
    font-weight: bold;
    background-color: black;
    color: white;
    padding: 22px;
}

.left-main-title a {
    color: white;
    text-decoration: none;
}

.left-menu-box {
    padding: 20px;
    border-bottom: 1px solid #ddd;
}

.left-menu-title {
    font-size: 16px;
    font-weight: bold;
    margin-bottom: 15px;
}

.left-menu-box a {
    display: block;
    font-size: 14px;
    color: #555;
    text-decoration: none;
    padding: 9px 0;
}

.left-menu-box a:hover {
    color: #2563eb;
    font-weight: bold;
}

.left-delete {
    padding: 20px;
}

.left-delete a {
    color: #999;
    font-size: 14px;
    text-decoration: none;
}

.left-delete a:hover {
    color: red;
}

</style>

<div class="mypage-left">

    <div class="left-main-title">

        <a href="mypage_main.jsp">
            마이페이지
        </a>

    </div>

    <div class="left-menu-box">

        <div class="left-menu-title">
            나의 정보
        </div>

        <a href="memberUpdateForm.jsp">
            회원정보 수정
        </a>

        <a href="passwordForm.jsp">
            비밀번호 변경
        </a>

    </div>

    <div class="left-menu-box">

        <div class="left-menu-title">
            서비스 이용 내역
        </div>

        <a href="myEstimate.jsp">
            나의 견적
        </a>

        <a href="myRepair.jsp">
            수리 신청 내역
        </a>

        <a href="myRental.jsp">
            대여 신청 내역
        </a>

    </div>

    <div class="left-menu-box">

        <div class="left-menu-title">
            커뮤니티
        </div>

        <a href="myBoard.jsp">
            내가 작성한 글
        </a>

        <a href="myComment.jsp">
            내가 작성한 댓글
        </a>

        <a href="myLike.jsp">
            좋아요한 게시글
        </a>

        <a href="myInquiry.jsp">
            나의 문의 내역
        </a>

        <a href="myReport.jsp">
            나의 신고 내역
        </a>

    </div>

    <div class="left-delete">

        <a href="memberDeleteForm.jsp">
            회원 탈퇴
        </a>

    </div>

</div>