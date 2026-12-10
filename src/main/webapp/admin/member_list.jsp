<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 정렬 및 검색 파라미터 수신
    String sort = request.getParameter("sort");
    if (sort == null || sort.isEmpty()) sort = "latest";

    String[] roles = request.getParameterValues("role");
    List<String> roleList = (roles != null) ? Arrays.asList(roles) : new ArrayList<String>();
    boolean isAllRole = roleList.isEmpty() || roleList.contains("ALL");

    String searchType = request.getParameter("searchType");
    if (searchType == null) searchType = "all";

    String keyword = request.getParameter("keyword");
    if (keyword == null) keyword = "";
    keyword = keyword.trim();

    // 2. 페이징 계산
    int pageSize = 10;
    String pageNum = request.getParameter("pageNum");
    int currentPage = 1;
    try {
        if (pageNum != null && !pageNum.isEmpty()) {
            currentPage = Integer.parseInt(pageNum);
            if (currentPage < 1) currentPage = 1;
        }
    } catch (NumberFormatException e) {
        currentPage = 1;
    }

    int startRow = (currentPage - 1) * pageSize + 1;
    int endRow = currentPage * pageSize;

    // 3. DAO 조회
    MemberDao mdao = MemberDao.getInstance();
    String[] filterRoles = isAllRole ? null : roles;
    int count = mdao.countMember(filterRoles, searchType, keyword);
    ArrayList<MemberBean> memberList = new ArrayList<MemberBean>();
    if (count > 0) { 
        memberList = mdao.selectMemberPaging(startRow, endRow, filterRoles, searchType, keyword, sort);
    }

    // 4. 페이지 이동 시 검색 조건 유지용 쿼리스트링
    StringBuilder qs = new StringBuilder();
    if (!sort.isEmpty()) {
        qs.append("&sort=").append(URLEncoder.encode(sort, "UTF-8"));
    }
    if (!isAllRole) {
        for (String r : roleList) {
            qs.append("&role=").append(URLEncoder.encode(r, "UTF-8"));
        }
    }
    if (!searchType.isEmpty()) {
        qs.append("&searchType=").append(URLEncoder.encode(searchType, "UTF-8"));
    }
    if (!keyword.isEmpty()) {
        qs.append("&keyword=").append(URLEncoder.encode(keyword, "UTF-8"));
    }
    String queryParams = qs.toString();

    DecimalFormat df = new DecimalFormat("#,###");
%>

<title>TechOn - 회원 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">

    <main class="admin-main">

        <!-- 상단 정렬 빠른 선택 바 -->
        <div class="sub-select-bar">
            <form action="member_list.jsp" method="get" class="sub-select-wrap">
                <span class="sub-select-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="4" y="4" width="16" height="16" rx="2"/>
                        <path d="M9 9h6M9 13h6M9 17h4"/>
                    </svg>
                </span>
                <select name="sort" onchange="this.form.submit()">
                    <option value="latest" <%= "latest".equals(sort) ? "selected" : "" %>>최신 가입순</option>
                    <option value="oldest" <%= "oldest".equals(sort) ? "selected" : "" %>>오래된 가입순</option>
                    <option value="name" <%= "name".equals(sort) ? "selected" : "" %>>이름순</option>
                </select>
                <button type="submit" class="sub-select-btn" aria-label="정렬 변경">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <polyline points="6 9 12 15 18 9"/>
                    </svg>
                </button>
            </form>
        </div>

        <!-- 컨텐츠 본문 -->
        <div class="content-body">

            <div class="page-header">
                <h1 class="page-title">회원 관리</h1>
            </div>

            <!-- 검색 필터 폼 -->
            <form action="member_list.jsp" method="get" class="search-box">
                <input type="hidden" name="sort" value="<%=sort%>">

                <div class="search-row">
				    <div class="search-label">회원 권한</div>
				    <div class="checkbox-group">
				        <label class="checkbox-item">
				            <input type="checkbox" id="roleAll" name="role" value="ALL" <%= isAllRole ? "checked" : "" %>> 전체
				        </label>
				        <label class="checkbox-item">
				            <input type="checkbox" class="roleItem" name="role" value="USER" <%= (!isAllRole && roleList.contains("USER")) ? "checked" : "" %>> 일반회원 (USER)
				        </label>
				        <label class="checkbox-item">
				            <input type="checkbox" class="roleItem" name="role" value="ADMIN" <%= (!isAllRole && roleList.contains("ADMIN")) ? "checked" : "" %>> 관리자 (ADMIN)
				        </label>
				        <label class="checkbox-item">
				            <input type="checkbox" class="roleItem" name="role" value="BAN" <%= (!isAllRole && roleList.contains("BAN")) ? "checked" : "" %>> 정지회원 (BAN)
				        </label>
				        <label class="checkbox-item">
						    <input type="checkbox" class="roleItem" name="role" value="OUT" <%= (!isAllRole && roleList.contains("OUT")) ? "checked" : "" %>> 탈퇴회원 (OUT)
						</label>
				    </div>
				</div>

                <div class="search-row">
                    <div class="search-label">검색명</div>
                    <div class="search-input-wrap">
                        <select name="searchType" class="search-select">
                            <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체</option>
                            <option value="id" <%= "id".equals(searchType) ? "selected" : "" %>>아이디</option>
                            <option value="name" <%= "name".equals(searchType) ? "selected" : "" %>>이름</option>
                            <option value="nickname" <%= "nickname".equals(searchType) ? "selected" : "" %>>닉네임</option>
                            <option value="phone" <%= "phone".equals(searchType) ? "selected" : "" %>>연락처</option>
                            <option value="email" <%= "email".equals(searchType) ? "selected" : "" %>>이메일</option>
                        </select>
                        <input type="text" name="keyword" class="search-input" value="<%=keyword%>" placeholder="검색어를 입력해주세요.">
                        <button type="submit" class="btn-search">검색</button>
                    </div>
                </div>
            </form>

            <!-- 전체 건수 -->
            <div class="table-info">전체 <%=df.format(count)%>명</div>

            <!-- 데이터 테이블 -->
            <div class="table-card">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th width="7%">회원번호</th>
                            <th width="8%">권한</th>
                            <th width="12%">아이디</th>
                            <th width="10%">이름</th>
                            <th width="11%">닉네임</th>
                            <th width="13%">연락처</th>
                            <th width="18%">이메일</th>
                            <th width="11%">가입일</th>
                            <th width="10%">상세보기</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        if (memberList.isEmpty()) {
                    %>
                        <tr>
                            <td colspan="9" class="empty-row">조건에 맞는 회원이 없습니다.</td>
                        </tr>
                    <%
                        } else {
                        	for (MemberBean mb : memberList) {
                                String roleVal = (mb.getRole() != null) ? mb.getRole().trim().toUpperCase() : "USER";
                                String badgeClass = "status-green";
                                String roleLabel = "일반회원";

                                if ("ADMIN".equals(roleVal)) {
                                    badgeClass = "status-blue";
                                    roleLabel = "관리자";
                                } else if ("BAN".equals(roleVal)) {
                                    badgeClass = "status-orange"; // 회색으로 빼고 싶으면 status-gray
                                    roleLabel = "정지";
                                }else if ("OUT".equals(roleVal)) {
                                    badgeClass = "status-gray";
                                    roleLabel = "탈퇴";
                                }
                    %>
                        <tr>
                            <td><%=mb.getMem_num()%></td>
                            <td><span class="status-badge <%=badgeClass%>"><%=roleLabel%></span></td>
                            <td><%=mb.getId()%></td>
                            <td><%=mb.getName()%></td>
                            <td><%=mb.getNickname()%></td>
                            <td><%=mb.getPhone()%></td>
                            <td class="td-left"><%=mb.getEmail()%></td>
                            <td><%= (mb.getJoin_date() != null) ? mb.getJoin_date() : "-" %></td>
                            <td>
                                <button type="button" class="btn-detail"
                                        onclick="location.href='<%=request.getContextPath()%>/admin/member_detail.jsp?mem_num=<%=mb.getMem_num()%>&pageNum=<%=currentPage%>'">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                        <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                                    </svg>
                                    상세보기
                                </button>
                            </td>
                        </tr>
                    <%
                            }
                        }
                    %>
                    </tbody>
                </table>

                <!-- 하단 페이징 -->
                <%
                    if (count > 0) {
                        int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
                        int pageBlock = 10;
                        int startPage = ((currentPage - 1) / pageBlock * pageBlock) + 1;
                        int endPage = startPage + pageBlock - 1;
                        if (endPage > pageCount) {
                            endPage = pageCount;
                        }
                %>
                <div class="pagination">
                    <% if (startPage > pageBlock) { %>
                        <a class="page-link" href="member_list.jsp?pageNum=<%=startPage - pageBlock%><%=queryParams%>">이전</a>
                    <% } %>

                    <% for (int i = startPage; i <= endPage; i++) { %>
                        <a class="page-link <%= (i == currentPage) ? "active" : "" %>"
                           href="member_list.jsp?pageNum=<%=i%><%=queryParams%>"><%=i%></a>
                    <% } %>

                    <% if (endPage < pageCount) { %>
                        <a class="page-link" href="member_list.jsp?pageNum=<%=startPage + pageBlock%><%=queryParams%>">다음</a>
                    <% } %>
                </div>
                <%
                    }
                %>
            </div>

        </div>
    </main>
</div>

<script>
const roleAll = document.getElementById("roleAll");
const roleItems = document.querySelectorAll(".roleItem");

roleAll.addEventListener("change", function() {
    if (this.checked) {
        roleItems.forEach(item => item.checked = false);
    }
});

roleItems.forEach(item => {
    item.addEventListener("change", function() {
        if (this.checked) {
            roleAll.checked = false;
        } else {
            const anyChecked = Array.from(roleItems).some(el => el.checked);
            if (!anyChecked) roleAll.checked = true;
        }
    });
});
</script>

</body>
</html>