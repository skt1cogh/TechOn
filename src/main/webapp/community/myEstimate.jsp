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
        dao.getMyEstimates(mem_num);
%>

<style>

.history-box {
    width: 1000px;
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
    padding: 13px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
}

.history-table td {
    padding: 15px 10px;
    border-bottom: 1px solid #ddd;
    text-align: center;
    font-size: 14px;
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

</style>

<jsp:include page="/common/community_header.jsp"/>

<div class="history-box">

    <div class="history-title">
        나의 견적
    </div>

    <p align="right">
        총 <%=lists.size()%>건
    </p>

    <table class="history-table">

        <tr>
            <th width="10%">견적 번호</th>
            <th width="45%">견적 제목</th>
            <th width="25%">총 견적 금액</th>
            <th width="20%">작성일</th>
        </tr>

        <% if(lists.size() == 0){ %>

            <tr>
                <td colspan="4" height="100">
                    등록된 견적 내역이 없습니다.
                </td>
            </tr>

        <% }else{

            for(MyPageHistoryBean mb : lists){
        %>

            <tr>

                <td>
                    <%=mb.getEst_num()%>
                </td>

                <td>
                    <%-- [파트 3] 제목 누르면 견적서 상세로 이동 --%>
                    <a href="<%=request.getContextPath()%>/estimate/estimateDetail.jsp?est_num=<%=mb.getEst_num()%>"
                        style="color: black;">
                        <%=CommunityUtilDao.html(mb.getEst_title())%>
                    </a>
                </td>

                <td>
                    <%=String.format("%,.0f", mb.getTotal_price())%>원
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