<%@page import="java.net.URLEncoder"%>
<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@page import="repair.RepairBean"%>
<%@page import="repair.RepairDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    String encCate = URLEncoder.encode("수리", "UTF-8");

    int repair_num = 0;
    try {
        repair_num = Integer.parseInt(request.getParameter("repair_num").trim());
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='rental_repair.jsp?category=" + encCate + "';</script>");
        return;
    }

    RepairDao rdao = RepairDao.getInstance();
    RepairBean rb = rdao.selectRepairByNum(repair_num);
    if (rb == null) {
        out.println("<script>alert('존재하지 않는 수리 접수 내역입니다.'); location.href='rental_repair.jsp?category=" + encCate + "&pageNum=" + pageNum + "';</script>");
        return;
    }

    MemberDao mdao = MemberDao.getInstance();
    MemberBean mb = mdao.selectMemberByNum(rb.getMem_num());
    String memName = (mb != null && mb.getName() != null) ? mb.getName() : "-";
    String memPhone = (mb != null && mb.getPhone() != null) ? mb.getPhone() : "-";
    String memAddress = (mb != null && mb.getAddress() != null && !mb.getAddress().trim().isEmpty())
                        ? mb.getAddress() : "등록된 주소가 없습니다.";

    String stat = (rb.getRepair_status() != null) ? rb.getRepair_status().trim() : "접수대기";
    String symptom = (rb.getSymptom() != null) ? rb.getSymptom() : "";
    String diagnosis = (rb.getDiagnosis() != null) ? rb.getDiagnosis() : "";
    String regDateStr = (rb.getReg_date() != null) ? rb.getReg_date().toString() : "-";
%>

<title>TechOn - 수리 접수 상세 / 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">수리 접수 상세 / 관리</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=<%=encCate%>&pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="repair_statusPro.jsp" method="post" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">

                    <div class="info-grid">
                        <div class="form-group">
                            <label class="form-label">수리번호</label>
                            <input type="text" name="repair_num" class="form-control" value="<%=rb.getRepair_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">접수일</label>
                            <input type="text" class="form-control" value="<%=regDateStr%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">수리 상태<span class="req">*</span></label>
                            <select name="repair_status" class="form-control" autocomplete="off" required>
                                <option value="접수대기" <%= "접수대기".equals(stat) ? "selected" : "" %>>접수대기</option>
                                <option value="진단중" <%= "진단중".equals(stat) ? "selected" : "" %>>진단중</option>
                                <option value="진단완료" <%= "진단완료".equals(stat) ? "selected" : "" %>>진단완료</option>
                                <option value="수리중" <%= "수리중".equals(stat) ? "selected" : "" %>>수리중</option>
                                <option value="수리완료" <%= "수리완료".equals(stat) ? "selected" : "" %>>수리완료</option>
                                <option value="취소" <%= "취소".equals(stat) ? "selected" : "" %>>취소</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label">예상 / 확정 수리비 (원)</label>
                            <input type="number" name="repair_cost" class="form-control" min="0" step="1000"
                                   value="<%=rb.getRepair_cost()%>" placeholder="수리비를 입력하세요 (숫자만)">
                        </div>

                        <div class="form-group">
                            <label class="form-label">수리 분류</label>
                            <input type="text" class="form-control" value="<%=rb.getRepair_category()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">모델명</label>
                            <input type="text" class="form-control" value="<%=rb.getModel_name()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">수리 방식</label>
                            <input type="text" class="form-control" value="<%=rb.getRepair_method()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">회원번호</label>
                            <input type="text" class="form-control" value="<%=rb.getMem_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">신청자 이름</label>
                            <input type="text" class="form-control" value="<%=memName%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">연락처</label>
                            <input type="text" class="form-control" value="<%=memPhone%>" readonly>
                        </div>

                        <div class="form-group full">
                            <label class="form-label">회원 주소 (방문/택배지)</label>
                            <input type="text" class="form-control" value="<%=memAddress%>" readonly>
                        </div>
                    </div>

                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">고장 증상 (고객 접수 내용)</label>
                            <textarea class="form-textarea" readonly style="background-color:#f8f9fa;"><%=symptom%></textarea>
                        </div>

                        <div class="form-group" style="margin-top: 16px;">
                            <label class="form-label">진단 결과 / 관리자 답변</label>
                            <textarea name="diagnosis" class="form-textarea"
                                      placeholder="진단 내용, 수리 가능 여부, 예상 소요 시간 등 고객에게 안내할 답변을 작성해주세요."><%=diagnosis%></textarea>
                        </div>
                    </div>

                    <div class="form-footer" style="justify-content: flex-end;">
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=<%=encCate%>&pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">답변 및 상태 저장</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

</body>
</html>