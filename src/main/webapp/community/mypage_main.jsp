<%@page import="community.MyPageDao"%>
<%@page import="java.util.ArrayList"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityUtilDao"%>
<%@page import="community.MyPageDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num == 0){
%>

    <script>
        alert("로그인 후 이용 가능합니다.");
        history.back();
    </script>

<%
        return;
    }

    String nickname = (String)session.getAttribute("mem_nickname");
    String name = (String)session.getAttribute("mem_name");
    String id = (String)session.getAttribute("mem_id");

    MyPageDao dao = MyPageDao.getInstance();

    int estimateCount = dao.getEstimateCount(mem_num);
    int repairCount = dao.getRepairCount(mem_num);
    int rentalCount = dao.getRentalCount(mem_num);
    int boardCount = dao.getBoardCount(mem_num);

    ArrayList<CommunityBean> boardLists =
        dao.getMyBoards(mem_num);

    ArrayList<CommunityBean> inquiryLists =
        dao.getMyInquiries(mem_num);
%>

<style>

.mypage-container {
    width: 1200px;
    margin: 50px auto;
    display: flex;
    gap: 40px;
    align-items: flex-start;
}

.mypage-content {
    flex: 1;
    min-width: 0;
}

.mypage-title {
    font-size: 28px;
    font-weight: bold;
    margin-bottom: 25px;
}

.profile-box {
    border: 1px solid #ddd;
    border-radius: 8px;
    padding: 25px;
    display: flex;
    align-items: center;
    gap: 20px;
}

.profile-icon {
    width: 80px;
    height: 80px;
    border-radius: 50%;
    background-color: #f0f0f0;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 35px;
    flex-shrink: 0;
}

.profile-name {
    font-size: 22px;
    font-weight: bold;
    margin-bottom: 10px;
}

.profile-info {
    font-size: 14px;
    color: #777;
    line-height: 1.8;
}

.profile-btn {
    margin-left: auto;
    padding: 10px 20px;
    border: none;
    border-radius: 5px;
    color: white;
    background-color: black;
    cursor: pointer;
}

.service-box {
    display: flex;
    gap: 15px;
    margin-top: 25px;
}

.service-item {
    flex: 1;
    border: 1px solid #ddd;
    border-radius: 8px;
    padding: 25px 10px;
    text-align: center;
    cursor: pointer;
}

.service-item:hover {
    background-color: #f7f7f7;
}

.service-name {
    font-size: 15px;
    color: #666;
}

.service-count {
    font-size: 28px;
    font-weight: bold;
    margin-top: 15px;
}

.mypage-section {
    margin-top: 40px;
}

.section-title {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 15px;
    font-size: 20px;
    font-weight: bold;
}

.more-link {
    font-size: 13px;
    font-weight: normal;
    color: #777;
    text-decoration: none;
}

.more-link:hover {
    text-decoration: underline;
}

.mypage-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.mypage-table th {
    padding: 12px;
    background-color: #f5f5f5;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
}

.mypage-table td {
    padding: 15px;
    border-bottom: 1px solid #ddd;
    font-size: 14px;
    text-align: center;
}

.mypage-table a {
    color: black;
    text-decoration: none;
}

.mypage-table a:hover {
    text-decoration: underline;
}

</style>

<jsp:include page="/common/community_header.jsp"/>

<div class="mypage-container">

    <%@ include file="mypage_left.jsp" %>

    <div class="mypage-content">

        <div class="mypage-title">
            마이페이지
        </div>

        <div class="profile-box">

            <div class="profile-icon">
                &#128100;
            </div>

            <div>

                <div class="profile-name">
                    <%=CommunityUtilDao.html(nickname)%>님
                </div>

                <div class="profile-info">

                    이름 : <%=CommunityUtilDao.html(name)%>

                    <br>

                    아이디 : <%=CommunityUtilDao.html(id)%>

                </div>

            </div>

            <input type="button"
                value="회원정보 수정"
                class="profile-btn"
                onclick="location.href='memberUpdateForm.jsp'">

        </div>

        <div class="service-box">

            <div class="service-item"
                onclick="location.href='myEstimate.jsp'">

                <div class="service-name">
                    나의 견적
                </div>

                <div class="service-count">
                    <%=estimateCount%>건
                </div>

            </div>

            <div class="service-item"
                onclick="location.href='myRepair.jsp'">

                <div class="service-name">
                    수리 신청
                </div>

                <div class="service-count">
                    <%=repairCount%>건
                </div>

            </div>

            <div class="service-item"
                onclick="location.href='myRental.jsp'">

                <div class="service-name">
                    대여 신청
                </div>

                <div class="service-count">
                    <%=rentalCount%>건
                </div>

            </div>

            <div class="service-item"
                onclick="location.href='myBoard.jsp'">

                <div class="service-name">
                    작성한 게시글
                </div>

                <div class="service-count">
                    <%=boardCount%>건
                </div>

            </div>

        </div>

        <div class="mypage-section">

            <div class="section-title">

                최근 작성한 게시글

                <a href="myBoard.jsp" class="more-link">
                    더보기 +
                </a>

            </div>

            <table class="mypage-table">

                <tr>
                    <th width="65%">제목</th>
                    <th width="20%">작성일</th>
                    <th width="15%">조회수</th>
                </tr>

                <% if(boardLists.size() == 0){ %>

                    <tr>
                        <td colspan="3" height="80">
                            작성한 게시글이 없습니다.
                        </td>
                    </tr>

                <% }else{

                    for(CommunityBean cb : boardLists){
                %>

                    <tr>

                        <td style="text-align:left;">

                            <a href="<%=request.getContextPath()%>/community/content.jsp?board_num=<%=cb.getBoard_num()%>">

                                <%=CommunityUtilDao.html(cb.getTitle())%>

                            </a>

                        </td>

                        <td><%=cb.getReg_date()%></td>

                        <td><%=cb.getView_count()%></td>

                    </tr>

                <%
                    }
                }
                %>

            </table>

        </div>

        <div class="mypage-section">

            <div class="section-title">

                최근 문의 내역

                <a href="myInquiry.jsp" class="more-link">
                    더보기 +
                </a>

            </div>

            <table class="mypage-table">

                <tr>
                    <th width="75%">문의 제목</th>
                    <th width="25%">작성일</th>
                </tr>

                <% if(inquiryLists.size() == 0){ %>

                    <tr>
                        <td colspan="2" height="80">
                            등록된 문의 내역이 없습니다.
                        </td>
                    </tr>

                <% }else{

                    for(CommunityBean cb : inquiryLists){
                %>

                    <tr>

                        <td style="text-align:left;">

                            <a href="<%=request.getContextPath()%>/community/content.jsp?board_num=<%=cb.getBoard_num()%>">

                                <%=CommunityUtilDao.html(cb.getTitle())%>

                            </a>

                        </td>

                        <td><%=cb.getReg_date()%></td>

                    </tr>

                <%
                    }
                }
                %>

            </table>

        </div>

    </div>

</div>

<%@ include file="/common/footer.jsp" %>