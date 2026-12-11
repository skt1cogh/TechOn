<%@page import="estimate.OrderDao"%>
<%@page import="estimate.OrderBean"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="member.MemberBean"%>
<%@page import="member.MemberDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 상단 카테고리 전환 ("회원" / "주문내역")
    String category = request.getParameter("category");
    if (category == null || category.trim().isEmpty()) {
        category = "회원";
    }
    boolean isOrder = "주문내역".equals(category);

    // 2. 공통 검색 및 페이징 파라미터
    String searchType = request.getParameter("searchType");
    if (searchType == null || searchType.trim().isEmpty()) searchType = "all";

    String keyword = request.getParameter("keyword");
    if (keyword == null) keyword = "";
    keyword = keyword.trim();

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

    // 3. 카테고리별 필터 파라미터 & DAO 조회
    String sort = request.getParameter("sort");
    if (sort == null || sort.isEmpty()) sort = "latest";

    String[] roles = request.getParameterValues("role");
    List<String> roleList = (roles != null) ? Arrays.asList(roles) : new ArrayList<String>();
    boolean isAllRole = roleList.isEmpty() || roleList.contains("ALL");

    String[] orderTypes = request.getParameterValues("order_type");
    List<String> orderTypeList = (orderTypes != null) ? Arrays.asList(orderTypes) : new ArrayList<String>();
    boolean isAllOrderType = orderTypeList.isEmpty() || orderTypeList.contains("ALL");

    String[] orderStatuses = request.getParameterValues("order_status");
    List<String> orderStatList = (orderStatuses != null) ? Arrays.asList(orderStatuses) : new ArrayList<String>();
    boolean isAllOrderStat = orderStatList.isEmpty() || orderStatList.contains("ALL");

    int count = 0;
    ArrayList<MemberBean> memberList = new ArrayList<MemberBean>();
    ArrayList<OrderBean> orderList = new ArrayList<OrderBean>();

    if (isOrder) {
        OrderDao odao = OrderDao.getInstance();
        String[] filterTypes = isAllOrderType ? null : orderTypes;
        String[] filterStats = isAllOrderStat ? null : orderStatuses;
        count = odao.countOrder(filterTypes, filterStats, searchType, keyword);
        if (count > 0) {
            orderList = odao.selectOrderPaging(startRow, endRow, filterTypes, filterStats, searchType, keyword);
        }
    } else {
        MemberDao mdao = MemberDao.getInstance();
        String[] filterRoles = isAllRole ? null : roles; 
        count = mdao.countMember(filterRoles, searchType, keyword);
        if (count > 0) {
            memberList = mdao.selectMemberPaging(startRow, endRow, filterRoles, searchType, keyword, sort);
        }
    }

    // 4. 페이징 링크용 쿼리스트링 유지
    StringBuilder qs = new StringBuilder();
    qs.append("&category=").append(URLEncoder.encode(category, "UTF-8"));
    if (isOrder) {
        if (!isAllOrderType) {
            for (String t : orderTypeList) {
                qs.append("&order_type=").append(URLEncoder.encode(t, "UTF-8"));
            }
        }
        if (!isAllOrderStat) {
            for (String s : orderStatList) {
                qs.append("&order_status=").append(URLEncoder.encode(s, "UTF-8"));
            }
        }
    } else {
        if (!sort.isEmpty()) {
            qs.append("&sort=").append(URLEncoder.encode(sort, "UTF-8"));
        }
        if (!isAllRole) {
            for (String r : roleList) {
                qs.append("&role=").append(URLEncoder.encode(r, "UTF-8"));
            }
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
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>

<title>TechOn - <%= isOrder ? "주문 내역 관리" : "회원 관리" %></title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">

    <main class="admin-main">

        <!-- 상단 카테고리 선택 바 (회원 관리 / 주문 내역) -->
        <div class="sub-select-bar">
            <form action="member_list.jsp" method="get" class="sub-select-wrap">
                <span class="sub-select-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="4" y="4" width="16" height="16" rx="2"/>
                        <path d="M9 9h6M9 13h6M9 17h4"/>
                    </svg>
                </span>
                <select name="category" onchange="this.form.submit()">
                    <option value="회원" <%= !isOrder ? "selected" : "" %>>회원 관리</option>
                    <option value="주문내역" <%= isOrder ? "selected" : "" %>>주문 내역</option>
                </select>
                <button type="submit" class="sub-select-btn" aria-label="카테고리 변경">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <polyline points="6 9 12 15 18 9"/>
                    </svg>
                </button>
            </form>
        </div>

        <!-- 컨텐츠 본문 -->
        <div class="content-body">

            <div class="page-header">
                <h1 class="page-title"><%= isOrder ? "주문 내역 관리" : "회원 관리" %></h1>
            </div>

            <!-- 검색 필터 폼 -->
            <form action="member_list.jsp" method="get" class="search-box">
                <input type="hidden" name="category" value="<%=category%>">

                <% if (!isOrder) { %>
                <!-- [회원 관리] 필터 -->
                <div class="search-row">
                    <div class="search-label">회원 권한</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkAll" name="role" value="ALL" <%= isAllRole ? "checked" : "" %>> 전체
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="role" value="USER" <%= (!isAllRole && roleList.contains("USER")) ? "checked" : "" %>> 일반회원 (USER)
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="role" value="ADMIN" <%= (!isAllRole && roleList.contains("ADMIN")) ? "checked" : "" %>> 관리자 (ADMIN)
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="role" value="BAN" <%= (!isAllRole && roleList.contains("BAN")) ? "checked" : "" %>> 정지회원 (BAN)
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="role" value="OUT" <%= (!isAllRole && roleList.contains("OUT")) ? "checked" : "" %>> 탈퇴회원 (OUT)
                        </label>
                    </div>
                </div>

                <div class="search-row">
                    <div class="search-label">검색명</div>
                    <div class="search-input-wrap">
                        <select name="sort" class="search-select">
                            <option value="latest" <%= "latest".equals(sort) ? "selected" : "" %>>최신 가입순</option>
                            <option value="oldest" <%= "oldest".equals(sort) ? "selected" : "" %>>오래된 가입순</option>
                            <option value="name" <%= "name".equals(sort) ? "selected" : "" %>>이름순</option>
                        </select>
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

                <% } else { %>
                <!-- [주문 내역] 필터 -->
                <div class="search-row">
                    <div class="search-label">주문 구분</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkAll" name="order_type" value="ALL" <%= isAllOrderType ? "checked" : "" %>> 전체
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_type" value="상품" <%= (!isAllOrderType && orderTypeList.contains("상품")) ? "checked" : "" %>> 상품
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_type" value="대여" <%= (!isAllOrderType && orderTypeList.contains("대여")) ? "checked" : "" %>> 대여
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_type" value="수리" <%= (!isAllOrderType && orderTypeList.contains("수리")) ? "checked" : "" %>> 수리
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_type" value="본체" <%= (!isAllOrderType && orderTypeList.contains("본체")) ? "checked" : "" %>> 본체 (임시)
                        </label>
                    </div>
                </div>

                <div class="search-row">
                    <div class="search-label">주문 상태</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkAll" name="order_status" value="ALL" <%= isAllOrderStat ? "checked" : "" %>> 전체
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_status" value="주문완료" <%= (!isAllOrderStat && orderStatList.contains("주문완료")) ? "checked" : "" %>> 주문완료
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_status" value="배송준비" <%= (!isAllOrderStat && orderStatList.contains("배송준비")) ? "checked" : "" %>> 배송준비
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_status" value="배송중" <%= (!isAllOrderStat && orderStatList.contains("배송중")) ? "checked" : "" %>> 배송중
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_status" value="배송완료" <%= (!isAllOrderStat && orderStatList.contains("배송완료")) ? "checked" : "" %>> 배송완료
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="checkItem" name="order_status" value="취소" <%= (!isAllOrderStat && orderStatList.contains("취소")) ? "checked" : "" %>> 취소
                        </label>
                    </div>
                </div>

                <div class="search-row">
                    <div class="search-label">검색명</div>
                    <div class="search-input-wrap">
                        <select name="searchType" class="search-select">
                            <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체</option>
                            <option value="order_num" <%= "order_num".equals(searchType) ? "selected" : "" %>>주문번호</option>
                            <option value="mem_id" <%= "mem_id".equals(searchType) ? "selected" : "" %>>주문자 아이디</option>
                            <option value="receiver" <%= "receiver".equals(searchType) ? "selected" : "" %>>수령인</option>
                            <option value="phone" <%= "phone".equals(searchType) ? "selected" : "" %>>연락처</option>
                            <option value="address" <%= "address".equals(searchType) ? "selected" : "" %>>배송지</option>
                        </select>
                        <input type="text" name="keyword" class="search-input" value="<%=keyword%>" placeholder="검색어를 입력해주세요.">
                        <button type="submit" class="btn-search">검색</button>
                    </div>
                </div>
                <% } %>
            </form>

            <!-- 전체 건수 -->
            <div class="table-info">전체 <%=df.format(count)%><%= isOrder ? "건" : "명" %></div>

            <!-- 데이터 테이블 -->
            <div class="table-card">
                <% if (!isOrder) { %>
                <!-- [회원 목록 테이블] -->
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
                                    badgeClass = "status-orange";
                                    roleLabel = "정지";
                                } else if ("OUT".equals(roleVal)) {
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

                <% } else { %>
                <!-- [주문 내역 테이블] -->
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th width="6%">번호</th>
                            <th width="7%">구분</th>
                            <th width="8%">주문상태</th>
                            <th width="12%">주문자(ID)</th>
                            <th width="8%">수령인</th>
                            <th width="12%">연락처</th>
                            <th width="18%">배송지</th>
                            <th width="10%">결제금액</th>
                            <th width="10%">주문일</th>
                            <th width="9%">상세보기</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        if (orderList.isEmpty()) {
                    %>
                        <tr>
                            <td colspan="10" class="empty-row">조건에 맞는 주문 내역이 없습니다.</td>
                        </tr>
                    <%
                        } else {
                            for (OrderBean ob : orderList) {
                                String typeVal = (ob.getOrder_type() != null) ? ob.getOrder_type().trim() : "상품";
                                String typeBadge = "status-blue";
                                String typeStyle = ""; 

                                if ("대여".equals(typeVal)) {
                                    typeBadge = "status-green";
                                } else if ("수리".equals(typeVal)) {
                                    typeBadge = "status-orange";
                                } else if ("본체".equals(typeVal)) {
                                    typeBadge = "";
                                    typeStyle = "style=\"background:#f3e8ff; color:#7e22ce;\"";
                                }

                                String stat = (ob.getOrder_status() != null) ? ob.getOrder_status().trim() : "주문완료";
                                String badgeClass = "status-blue";
                                if ("배송준비".equals(stat) || "배송중".equals(stat)) {
                                    badgeClass = "status-orange";
                                } else if ("배송완료".equals(stat)) {
                                    badgeClass = "status-green";
                                } else if ("취소".equals(stat)) {
                                    badgeClass = "status-gray";
                                }

                                String orderer = (ob.getMem_id() != null)
                                               ? ob.getMem_name() + " (" + ob.getMem_id() + ")"
                                               : "회원 #" + ob.getMem_num();
                    %>
                        <tr>
                            <td><%=ob.getOrder_num()%></td>
                            <td><span class="status-badge <%=typeBadge%>" <%=typeStyle%>><%=typeVal%></span></td>
                            <td><span class="status-badge <%=badgeClass%>"><%=stat%></span></td>
                            <td><%=orderer%></td>
                            <td><%=ob.getReceiver()%></td>
                            <td><%=ob.getPhone()%></td>
                            <td class="td-left"><%=ob.getAddress()%></td>
                            <td><%=df.format(ob.getTotal_price())%>원</td>
                            <td><%= (ob.getOrder_date() != null) ? sdf.format(ob.getOrder_date()) : "-" %></td>
                            <td>
                                <button type="button" class="btn-detail"
                                        onclick="location.href='<%=request.getContextPath()%>/admin/order_detail.jsp?order_num=<%=ob.getOrder_num()%>&pageNum=<%=currentPage%>'">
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
                <% } %>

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
document.querySelectorAll(".checkbox-group").forEach(group => {
    const allBox = group.querySelector(".checkAll");
    const items = group.querySelectorAll(".checkItem");
    if (!allBox) return;

    allBox.addEventListener("change", function() {
        if (this.checked) {
            items.forEach(item => item.checked = false);
        }
    });

    items.forEach(item => {
        item.addEventListener("change", function() {
            if (this.checked) {
                allBox.checked = false;
            } else {
                const anyChecked = Array.from(items).some(el => el.checked);
                if (!anyChecked) allBox.checked = true;
            }
        });
    });
});
</script>

</body>
</html>