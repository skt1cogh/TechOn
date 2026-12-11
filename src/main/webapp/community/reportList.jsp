<%@page import="java.util.ArrayList"%>
<%@page import="community.BoardReportBean"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    CommunityDao dao = CommunityDao.getInstance();

    if(!dao.isAdmin(mem_num)){
%>

    <script>
        alert("관리자만 접근할 수 있습니다.");
        location.href="boardList.jsp";
    </script>

<%
        return;
    }

    ArrayList<BoardReportBean> lists =
        dao.getReports(mem_num);

    // 페이징: 한 페이지에 10개, 페이지 번호는 10개씩 표시
    int pageSize = 10;
    int pageBlock = 10;
    int totalCount = lists.size();
    int pageCount = totalCount / pageSize
        + (totalCount % pageSize == 0 ? 0 : 1);

    int currentPage = CommunityUtilDao.positiveInt(
        request.getParameter("pageNum"));

    if(currentPage < 1){
        currentPage = 1;
    }

    if(currentPage > Math.max(1, pageCount)){
        currentPage = Math.max(1, pageCount);
    }

    int startRow = (currentPage - 1) * pageSize;
    int endRow = startRow + Math.min(pageSize, totalCount - startRow);
    int startPage = ((currentPage - 1) / pageBlock) * pageBlock + 1;
    int endPage = Math.min(startPage + pageBlock - 1, pageCount);


    String csrf = CommunityUtilDao.csrf(session);
%>

<style>

.report-list-box {
    width: 1200px;
    max-width: 95%;
    margin: 40px auto;
}

.report-list-title {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 20px;
}

.report-list-table {
    width: 100%;
    border-collapse: collapse;
    border-top: 2px solid black;
}

.report-list-table th {
    background-color: #f5f5f5;
    padding: 12px;
    border-bottom: 1px solid #ccc;
    font-size: 14px;
}

.report-list-table td {
    padding: 12px;
    border-bottom: 1px solid #ddd;
    font-size: 14px;
    text-align: center;
    overflow-wrap: anywhere;
}

.report-list-table a {
    color: black;
    text-decoration: none;
}

.report-list-table a:hover {
    text-decoration: underline;
}

.report-list-table select {
    height: 30px;
    border: 1px solid #ccc;
    border-radius: 5px;
}

.report-list-btn {
    background-color: black;
    color: white;
    border: none;
    border-radius: 5px;
    padding: 8px 15px;
    cursor: pointer;
}

.report-status-wait {
    color: #e67e22;
    font-weight: bold;
}

.report-status-complete {
    color: green;
    font-weight: bold;
}

.report-status-reject {
    color: red;
    font-weight: bold;
}

.report-status-block { color: #b45309; font-weight: bold; }
.report-status-delete { color: #dc2626; font-weight: bold; }
.report-status-restore { color: #15803d; font-weight: bold; }

.report-detail {
    white-space: pre-wrap;
    overflow-wrap: anywhere;
    text-align: left;
}


/* 페이지 번호 */
.list-pagination {
    display: flex;
    justify-content: center;
    align-items: center;
    flex-wrap: wrap;
    gap: 5px;
    margin: 25px 0 15px;
}

.list-pagination a,
.list-pagination strong {
    display: inline-block;
    min-width: 32px;
    padding: 8px 10px;
    border: 1px solid #ddd;
    border-radius: 4px;
    color: #333;
    font-size: 14px;
    text-align: center;
    text-decoration: none;
}

.list-pagination a:hover {
    background-color: #f5f5f5;
    color: #2563eb;
}

.list-pagination strong {
    background-color: black;
    border-color: black;
    color: white;
}

</style>

<%@ include file="/common/community_header.jsp" %>

<div class="report-list-box">

    <div class="report-list-title">
        게시글 신고 관리
    </div>

    <div style="margin-bottom: 15px;">
        전체 신고 : <%=lists.size()%>건
    </div>

    <table class="report-list-table">

        <tr>
            <th width="5%">번호</th>
            <th width="20%">게시글 제목</th>
            <th width="10%">신고자</th>
            <th width="10%">신고 사유</th>
            <th width="20%">상세 내용</th>
            <th width="10%">신고일</th>
            <th width="10%">처리 상태</th>
            <th width="15%">상태 변경</th>
        </tr>

        <%
            if(lists.size() == 0){
        %>

        <tr>
            <td colspan="8" height="150">
                접수된 신고가 없습니다.
            </td>
        </tr>

        <%
            }else{

                for(int row = startRow; row < endRow; row++){
                    BoardReportBean rb = lists.get(row);
        %>

        <tr>

            <td><%=rb.getReport_num()%></td>

            <td style="text-align: left;">

                <a href="content.jsp?board_num=<%=rb.getBoard_num()%>">

                    <%=CommunityUtilDao.html(rb.getTitle())%>

                </a>

            </td>

            <td>
                <%=CommunityUtilDao.html(rb.getNickname())%>
            </td>

            <td>
                <%=CommunityUtilDao.html(rb.getReason())%>
            </td>

            <td>

                <div class="report-detail"><%=CommunityUtilDao.html(rb.getContent())%></div>

            </td>

            <td>
                <%=rb.getReg_date()%>
            </td>

            <td>

                <% if("차단".equals(rb.getStatus())){ %>
                    <span class="report-status-block">차단</span>
                <% }else if("삭제".equals(rb.getStatus())){ %>
                    <span class="report-status-delete">삭제</span>
                <% }else if("복구".equals(rb.getStatus())){ %>
                    <span class="report-status-restore">복구</span>
                <% }else if("처리대기".equals(rb.getStatus())){ %>

                    <span class="report-status-wait">
                        처리대기
                    </span>

                <% }else if("처리완료".equals(rb.getStatus())){ %>

                    <span class="report-status-complete">
                        처리완료
                    </span>

                <% }else if("반려".equals(rb.getStatus())){ %>

                    <span class="report-status-reject">
                        반려
                    </span>

                <% }else{ %>

                    <%=CommunityUtilDao.html(rb.getStatus())%>

                <% } %>

            </td>

            <td>

                <form method="post" action="reportStatusPro.jsp"
                    onsubmit="return confirm('신고 처리 상태를 변경하시겠습니까?')">

                    <input type="hidden" name="report_num"
                        value="<%=rb.getReport_num()%>">

                    <input type="hidden" name="csrf"
                        value="<%=csrf%>">

                    <input type="hidden" name="pageNum"
                        value="<%=currentPage%>">

                    <select name="status" required>
                        <option value="">선택</option>
                        <option value="차단"
                            <%="차단".equals(rb.getStatus()) ? "selected" : ""%>>차단</option>
                        <option value="삭제"
                            <%="삭제".equals(rb.getStatus()) ? "selected" : ""%>>삭제</option>
                        <% if("차단".equals(rb.getStatus())
                            || "삭제".equals(rb.getStatus())){ %>
                            <option value="복구">복구</option>
                        <% } %>
                    </select>

                    <input type="submit" value="변경"
                        class="report-list-btn">

                </form>

            </td>

        </tr>

        <%
                }
            }
        %>

    </table>

<% if(pageCount > 0){ %>
    <nav class="list-pagination" aria-label="페이지 이동">

        <% if(startPage > 1){ %>
            <a href="reportList.jsp?pageNum=<%=startPage - 1%>">이전</a>
        <% } %>

        <% for(int p = startPage; p <= endPage; p++){ %>
            <% if(p == currentPage){ %>
                <strong aria-current="page"><%=p%></strong>
            <% }else{ %>
                <a href="reportList.jsp?pageNum=<%=p%>"><%=p%></a>
            <% } %>
        <% } %>

        <% if(endPage < pageCount){ %>
            <a href="reportList.jsp?pageNum=<%=endPage + 1%>">다음</a>
        <% } %>

    </nav>
<% } %>


    <div align="right" style="margin-top: 20px;">

        <input type="button" value="게시판 목록"
            class="report-list-btn"
            onclick="location.href='boardList.jsp'">

    </div>

</div>

<%@ include file="/common/footer.jsp" %>
