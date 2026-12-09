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
        dao.getMyRepairs(mem_num);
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

.repair-status {
    color: #2563eb;
    font-weight: bold;
}

</style>

<jsp:include page="/common/community_header.jsp"/>

<div class="history-box">

    <div class="history-title">
        수리 신청 내역
    </div>

    <p align="right">
        총 <%=lists.size()%>건
    </p>

    <table class="history-table">

        <tr>
            <th width="6%">번호</th>
            <th width="9%">수리 종류</th>
            <th width="15%">모델명</th>
            <th width="18%">고장 증상</th>
            <th width="10%">수리 방법</th>
            <th width="10%">수리 비용</th>
            <th width="12%">진단 내용</th>
            <th width="10%">처리 상태</th>
            <th width="10%">신청일</th>
        </tr>

        <% if(lists.size() == 0){ %>

            <tr>
                <td colspan="9" height="100">
                    수리 신청 내역이 없습니다.
                </td>
            </tr>

        <% }else{

            for(MyPageHistoryBean mb : lists){
        %>

            <tr>

                <td>
                    <%=mb.getRepair_num()%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getRepair_category())%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getModel_name())%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getSymptom())%>
                </td>

                <td>
                    <%=CommunityUtilDao.html(
                        mb.getRepair_method())%>
                </td>

                <td>

                    <% if(mb.getRepair_cost() == null){ %>

                        미정

                    <% }else{ %>

                        <%=String.format("%,.0f",
                            mb.getRepair_cost())%>원

                    <% } %>

                </td>

                <td>

                    <% if(mb.getDiagnosis() == null){ %>

                        진단 대기

                    <% }else{ %>

                        <%=CommunityUtilDao.html(
                            mb.getDiagnosis())%>

                    <% } %>

                </td>

                <td class="repair-status">
                    <%=CommunityUtilDao.html(
                        mb.getRepair_status())%>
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