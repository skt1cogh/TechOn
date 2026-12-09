<%@page import="java.util.ArrayList"%>
<%@page import="community.MyPageHistoryBean"%>
<%@page import="community.MyPageHistoryDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){

        response.sendRedirect(
            request.getContextPath() + "/member/login.jsp");

        return;
    }

    MyPageHistoryDao dao = MyPageHistoryDao.getInstance();

    ArrayList<MyPageHistoryBean> lists =
        dao.getMyRentals(mem_num);
%>

<style>

.history-box {
    width: 1200px;
    max-width: 95%;
    margin: 40px auto;
}

.history-title {
    text-align: center;
    font-size: 26px;
    font-weight: bold;
    margin-bottom: 25px;
}

.history-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.history-table th {
    background-color: #f5f5f5;
    padding: 12px 5px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
}

.history-table td {
    padding: 15px 5px;
    border-bottom: 1px solid #ddd;
    text-align: center;
    font-size: 13px;
    overflow-wrap: anywhere;
}

.history-table tr:hover td {
    background-color: #fafafa;
}

.history-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 10px 25px;
    cursor: pointer;
}

.history-bottom {
    text-align: center;
    margin-top: 25px;
}

.rental-status {
    color: #2563eb;
    font-weight: bold;
}

</style>

<jsp:include page="/common/community_header.jsp"/>

<div class="history-box">

    <div class="history-title">
        대여 신청 내역
    </div>

    <p align="right">
        총 <%=lists.size()%>건
    </p>

    <table class="history-table">

        <tr>
            <th width="6%">번호</th>
            <th width="19%">대여 상품</th>
            <th width="10%">대여 방법</th>
            <th width="10%">대여 시작일</th>
            <th width="10%">반납 예정일</th>
            <th width="12%">대여 비용</th>
            <th width="13%">요청사항</th>
            <th width="10%">처리 상태</th>
            <th width="10%">신청일</th>
        </tr>

        <% if(lists.size() == 0){ %>

            <tr>
                <td colspan="9" height="100">
                    대여 신청 내역이 없습니다.
                </td>
            </tr>

        <% }else{

            for(MyPageHistoryBean mb : lists){
        %>

            <tr>

                <td>
                    <%=mb.getRental_num()%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getModel_name())%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getRental_method())%>
                </td>

                <td>
                    <%=mb.getStart_date()%>
                </td>

                <td>
                    <%=mb.getEnd_date()%>
                </td>

                <td>
                    <%=String.format("%,.0f",
                        mb.getRental_cost())%>원
                </td>

                <td>

                    <% if(mb.getRental_note() == null){ %>

                        -

                    <% }else{ %>

                        <%=CommunityUtilDao.html(
                            mb.getRental_note())%>

                    <% } %>

                </td>

                <td class="rental-status">
                    <%=CommunityUtilDao.html(
                        mb.getRental_status())%>
                </td>

                <td>
                    <%=mb.getReg_date()%>
                </td>

            </tr>

        <%
            }
        }
        %>

    </table>

    <div class="history-bottom">

        <input type="button" value="마이페이지"
            class="history-btn"
            onclick="location.href='mypage_main.jsp'">

    </div>

</div>

<jsp:include page="/common/footer.jsp"/>