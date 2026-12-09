<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int left_mem_num = CommunityUtilDao.memberNum(session);

    boolean leftAdmin =
        CommunityDao.getInstance().isAdmin(left_mem_num);
%>

<style>

.mypage-left {
    width: 220px;
    flex-shrink: 0;
    font-family: 'Pretendard', 'Noto Sans KR', sans-serif;
}

.mypage-left-title {
    background-color: black;
    color: white;
    font-size: 20px;
    font-weight: bold;
    text-align: center;
    padding: 20px 10px;
}

.mypage-left-title a {
    color: white;
    text-decoration: none;
}

.mypage-left-menu {
    border: 1px solid #ddd;
    padding: 15px;
}

.mypage-menu-group {
    margin-bottom: 20px;
    padding-bottom: 15px;
    border-bottom: 1px solid #ddd;
}

.mypage-menu-title {
    font-size: 15px;
    font-weight: bold;
    color: black;
    margin-bottom: 10px;
}

.mypage-menu-group a {
    display: block;
    font-size: 14px;
    color: #555;
    text-decoration: none;
    padding: 10px 5px;
}

.mypage-menu-group a:hover {
    background-color: #f5f5f5;
    color: #3b82f6;
}

/* 관리자 메뉴 */

.admin-menu-title {
    color: #2563eb;
    font-size: 15px;
    font-weight: bold;
    margin-bottom: 10px;
}

.admin-menu a {
    color: #2563eb;
    font-weight: 600;
}

.admin-menu a:hover {
    background-color: #eff6ff;
    color: #1d4ed8;
}

.member-delete {
    display: block;
    color: red;
    text-decoration: none;
    font-size: 14px;
    padding: 10px 5px;
}

.member-delete:hover {
    text-decoration: underline;
}

</style>

<div class="mypage-left">

    <div class="mypage-left-title">

        <a href="mypage_main.jsp">
            마이페이지
        </a>

    </div>

    <div class="mypage-left-menu">

        <!-- 회원정보 관리 -->

        <div class="mypage-menu-group">

            <div class="mypage-menu-title">
                회원정보 관리
            </div>

            <a href="memberUpdateForm.jsp">
                회원정보 수정
            </a>

            <a href="passwordForm.jsp">
                비밀번호 변경
            </a>

        </div>

        <% if(leftAdmin){ %>

            <!-- 관리자 요청 관리 -->

            <div class="mypage-menu-group admin-menu">

                <div class="admin-menu-title">
                    관리자 요청 관리
                </div>

                <a href="reportList.jsp">
                    신고 요청
                </a>

                <a href="boardList.jsp?category=inquiry">
                    문의 요청
                </a>

                <a href="boardList.jsp?category=suggestion">
                    요구 요청
                </a>

            </div>

        <% }else{ %>

            <!-- 일반 회원 서비스 이용내역 -->

            <div class="mypage-menu-group">

                <div class="mypage-menu-title">
                    서비스 이용내역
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

        <% } %>

        <!-- 커뮤니티 활동 -->

        <div class="mypage-menu-group">

            <div class="mypage-menu-title">
                커뮤니티 활동
            </div>

            <a href="myBoard.jsp">
                내가 작성한 게시글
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

        <!-- 회원탈퇴 -->

        <a href="memberDeleteForm.jsp"
            class="member-delete">

            회원탈퇴

        </a>

    </div>

</div>