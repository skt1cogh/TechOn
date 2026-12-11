<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    int mem_num = 0;
    try {
        mem_num = Integer.parseInt(request.getParameter("mem_num").trim());
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='member_list.jsp';</script>");
        return;
    }

    MemberDao mdao = MemberDao.getInstance();
    MemberBean mb = mdao.selectMemberByNum(mem_num);
    if (mb == null) {
        out.println("<script>alert('존재하지 않는 회원입니다.'); location.href='member_list.jsp?pageNum=" + pageNum + "';</script>");
        return;
    }

    String roleVal = (mb.getRole() != null) ? mb.getRole().trim().toUpperCase() : "USER";
    String joinDate = (mb.getJoin_date() != null) ? mb.getJoin_date().toString() : "-";
    String address = (mb.getAddress() != null) ? mb.getAddress() : "";
%>

<title>TechOn - 회원 상세 / 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">회원 상세 / 관리</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/member_list.jsp?pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="member_updatePro.jsp" method="post" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">

                    <div class="info-grid">
                        <div class="form-group">
                            <label class="form-label">회원번호</label>
                            <input type="text" name="mem_num" class="form-control" value="<%=mb.getMem_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">가입일</label>
                            <input type="text" class="form-control" value="<%=joinDate%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">아이디</label>
                            <input type="text" class="form-control" value="<%=mb.getId()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">회원 권한<span class="req">*</span></label>
                            <select name="role" class="form-control" autocomplete="off" required>
                                <option value="USER" <%= "USER".equals(roleVal) ? "selected" : "" %>>일반회원 (USER)</option>
                                <option value="ADMIN" <%= "ADMIN".equals(roleVal) ? "selected" : "" %>>관리자 (ADMIN)</option>
                                <option value="BAN" <%= "BAN".equals(roleVal) ? "selected" : "" %>>정지회원 (BAN)</option>
                                <option value="OUT" <%= "OUT".equals(roleVal) ? "selected" : "" %>>탈퇴회원 (OUT)</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label">이름</label>
                            <input type="text" class="form-control" value="<%=mb.getName()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">닉네임</label>
                            <input type="text" class="form-control" value="<%=mb.getNickname()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">연락처</label>
                            <input type="text" class="form-control" value="<%=mb.getPhone()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">이메일</label>
                            <input type="text" class="form-control" value="<%=mb.getEmail()%>" readonly>
                        </div>

                        <div class="form-group full">
                            <label class="form-label">주소</label>
                            <input type="text" class="form-control" value="<%=address%>" readonly>
                        </div>
                    </div>

                    <div class="form-footer">
                        <button type="button" class="btn-danger" onclick="deleteMember()">회원 삭제</button>
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/member_list.jsp?pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">권한 저장</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

<script>
function deleteMember() {
    if (confirm("정말 이 회원을 삭제하시겠습니까?")) {
        location.href = "member_deletePro.jsp?mem_num=<%=mb.getMem_num()%>&pageNum=<%=pageNum%>";
    }
}
</script>

</body>
</html>