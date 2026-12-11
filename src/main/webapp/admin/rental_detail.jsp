<%@page import="java.text.DecimalFormat"%>
<%@page import="member.MemberBean"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    int rental_num = 0;
    try {
        rental_num = Integer.parseInt(request.getParameter("rental_num").trim());
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='rental_repair.jsp?category=" + java.net.URLEncoder.encode("대여", "UTF-8") + "';</script>");
        return;
    }

    RentalDao rdao = RentalDao.getInstance();
    RentalBean rnb = rdao.selectRentalByNum(rental_num);  // DAO 단건 조회 메서드명에 맞춰 확인 
    if (rnb == null) {
        out.println("<script>alert('존재하지 않는 대여 내역입니다.'); location.href='rental_repair.jsp?category=" + java.net.URLEncoder.encode("대여", "UTF-8") + "&pageNum=" + pageNum + "';</script>");
        return;
    }
    	MemberBean mb = rdao.getMember(rnb.getMem_num()); 
        String memAddress = (mb != null && mb.getAddress() != null && !mb.getAddress().trim().isEmpty())
                            ? mb.getAddress() : "등록된 주소가 없습니다.";
        String memName = (mb != null && mb.getName() != null) ? mb.getName() : "-";
        String memPhone = (mb != null && mb.getPhone() != null) ? mb.getPhone() : "-";

    String stat = (rnb.getRental_status() != null) ? rnb.getRental_status().trim() : "신청완료";
    String note = (rnb.getRental_note() != null) ? rnb.getRental_note() : "";
    DecimalFormat df = new DecimalFormat("#,###");
%>

<title>TechOn - 대여 신청 상세 / 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">대여 신청 상세 / 관리</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=대여&pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="rental_statusPro.jsp" method="post" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">

                    <div class="info-grid">
                        <div class="form-group">
                            <label class="form-label">대여번호</label>
                            <input type="text" name="rental_num" class="form-control" value="<%=rnb.getRental_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">신청일</label>
                            <input type="text" class="form-control" value="<%=rnb.getReg_date()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">대여 상태<span class="req">*</span></label>
                            <select name="rental_status" class="form-control" autocomplete="off" required>
                                <option value="신청완료" <%= "신청완료".equals(stat) ? "selected" : "" %>>신청완료</option>
                                <option value="대여중" <%= "대여중".equals(stat) ? "selected" : "" %>>대여중</option>
                                <option value="반납완료" <%= "반납완료".equals(stat) ? "selected" : "" %>>반납완료</option>
                                <option value="취소" <%= "취소".equals(stat) ? "selected" : "" %>>취소</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label">회원번호</label>
                            <input type="text" class="form-control" value="<%=rnb.getMem_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">대여상품번호</label>
                            <input type="text" class="form-control" value="<%=rnb.getRental_prod_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">대여방식</label>
                            <input type="text" class="form-control" value="<%=rnb.getRental_method()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">대여기간</label>
                            <input type="text" class="form-control" value="<%=rnb.getStart_date()%> ~ <%=rnb.getEnd_date()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">총 대여비</label>
                            <input type="text" class="form-control" value="<%=df.format(rnb.getRental_cost())%>원" readonly>
                        </div>
                        <div class="form-group full">
                            <label class="form-label">회원 주소 (배송지)</label>
                            <input type="text" class="form-control" value="<%=memAddress%>" readonly>
                        </div>
                        <div class="form-group">
                            <label class="form-label">신청자 이름</label>
                            <input type="text" class="form-control" value="<%=memName%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">연락처</label>
                            <input type="text" class="form-control" value="<%=memPhone%>" readonly>
                        </div>
                    </div>
                        
                        

                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">요청사항 / 관리자 메모</label>
                            <textarea name="rental_note" class="form-textarea"><%=note%></textarea>
                        </div>
                    </div>

                    <div class="form-footer" style="justify-content: flex-end;">
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=대여&pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">상태 저장</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div> 



</body>
</html>