<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    /* 관리자 권한 체크 (테스트 완료 후 주석 해제해서 사용하세요)
    String mem_id = (String) session.getAttribute("mem_id");
    if (!"admin".equals(mem_id)) {
%>
<script>
const statusAll = document.getElementById("statusAll");
const statusItems = document.querySelectorAll(".statusItem");

statusAll.addEventListener("change", function() {
    if (this.checked) {
        statusItems.forEach(item => item.checked = false);
    }
});

statusItems.forEach(item => {
    item.addEventListener("change", function() {
        if (this.checked) {
            statusAll.checked = false;
        } else {
            const anyChecked = Array.from(statusItems).some(el => el.checked);
            if (!anyChecked) statusAll.checked = true;
        }
    });
});
</script>
        <script>
            alert("관리자만 접근할 수 있습니다.");
            location.href = "<%=request.getContextPath()%>/member/login.jsp";
        </script>
<%
        return;
    }
    */

    // 1. 검색 및 필터 파라미터 수신
    String category = request.getParameter("category");
    if (category == null) category = "";

    String[] statuses = request.getParameterValues("status");
    List<String> statusList = (statuses != null) ? Arrays.asList(statuses) : new ArrayList<String>();
    boolean isAllStatus = statusList.isEmpty() || statusList.contains("ALL");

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

    // 3. DAO 조회 (필터 + 페이징 적용)
    ProductDao pdao = ProductDao.getInstance();
    String[] filterStatuses = isAllStatus ? null : statuses;
    int count = pdao.countProduct(category, filterStatuses, searchType, keyword);
    ArrayList<ProductBean> pbar = new ArrayList<ProductBean>();
    if (count > 0) {
        pbar = pdao.selectProductPaging(startRow, endRow, category, filterStatuses, searchType, keyword); 
    }

    // 4. 페이지 이동 시 검색 조건 유지를 위한 쿼리스트링 생성
    StringBuilder qs = new StringBuilder();
    if (!category.isEmpty()) {
        qs.append("&category=").append(URLEncoder.encode(category, "UTF-8"));
    }
    if (!isAllStatus) {
        for (String st : statusList) {
            qs.append("&status=").append(URLEncoder.encode(st, "UTF-8"));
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

<title>TechOn - 관리자 페이지</title>

<%@ include file="admin_header.jsp" %>



<body>

<div class="admin-container">

    <!-- 우측 메인 영역 -->
    <main class="admin-main">

        <!-- 상단 카테고리 빠른 선택 바 -->
        <div class="sub-select-bar">
            <form action="admin_main.jsp" method="get" class="sub-select-wrap">
                <span class="sub-select-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="4" y="4" width="16" height="16" rx="2"/>
                        <path d="M9 9h6M9 13h6M9 17h4"/> 
                    </svg>
                </span>
                <select name="category" onchange="this.form.submit()">
                    <option value="" <%= "".equals(category) ? "selected" : "" %>>전체 카테고리 선택</option>
                    <option value="cpu" <%= "cpu".equals(category) ? "selected" : "" %>>CPU</option>
                    <option value="gpu" <%= "gpu".equals(category) ? "selected" : "" %>>그래픽카드</option>
                    <option value="ram" <%= "ram".equals(category) ? "selected" : "" %>>SSD메모리</option>
                    <option value="hdd" <%= "hdd".equals(category) ? "selected" : "" %>>HDD메모리</option>
                    <option value="mainboard" <%= "mainboard".equals(category) ? "selected" : "" %>>메인보드</option>
                    <option value="ssd" <%= "ssd".equals(category) ? "selected" : "" %>>SSD / 저장장치</option>
                    <option value="power" <%= "power".equals(category) ? "selected" : "" %>>파워</option>
                    <option value="case" <%= "case".equals(category) ? "selected" : "" %>>케이스 / 쿨러</option>
                </select>
                <button type="submit" class="sub-select-btn" aria-label="카테고리 이동">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <polyline points="6 9 12 15 18 9"/>
                    </svg>
                </button>
            </form>
        </div>

        <!-- 컨텐츠 본문 -->
        <div class="content-body">

            <!-- 제목 & 신규등록 버튼 -->
            <div class="page-header">
                <h1 class="page-title">상품 관리</h1>
                <button type="button" class="btn-primary" onclick="location.href='<%=request.getContextPath()%>/product/productForm.jsp'">+ 신규등록</button>
            </div>

            <!-- 검색 필터 폼 -->
            <form action="admin_main.jsp" method="get" class="search-box">
                <!-- 상단에서 선택한 카테고리 유지 -->
                <input type="hidden" name="category" value="<%=category%>">

                <div class="search-row">
                    <div class="search-label">검색옵션</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" id="statusAll" name="status" value="ALL" <%= isAllStatus ? "checked" : "" %>> 전체
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="statusItem" name="status" value="판매중" <%= (!isAllStatus && statusList.contains("판매중")) ? "checked" : "" %>> 판매중
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="statusItem" name="status" value="품절" <%= (!isAllStatus && statusList.contains("품절")) ? "checked" : "" %>> 품절
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="statusItem" name="status" value="입고대기" <%= (!isAllStatus && statusList.contains("입고대기")) ? "checked" : "" %>> 입고대기
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" class="statusItem" name="status" value="숨김" <%= (!isAllStatus && statusList.contains("숨김")) ? "checked" : "" %>> 숨김
                        </label>
                    </div>
                </div>

                <div class="search-row">
                    <div class="search-label">검색명</div>
                    <div class="search-input-wrap">
                        <select name="searchType" class="search-select">
                            <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체</option>
                            <option value="pname" <%= "pname".equals(searchType) ? "selected" : "" %>>상품명</option>
                            <option value="pcode" <%= "pcode".equals(searchType) ? "selected" : "" %>>제품번호</option>
                            <option value="brand" <%= "brand".equals(searchType) ? "selected" : "" %>>제조사</option>
                        </select>
                        <input type="text" name="keyword" class="search-input" value="<%=keyword%>" placeholder="검색어를 입력해주세요.">
                        <button type="submit" class="btn-search">검색</button>
                    </div>
                </div>
            </form>

            <!-- 전체 건수 -->
            <div class="table-info">전체 <%=df.format(count)%>건</div>

            <!-- 데이터 테이블 -->
            <div class="table-card">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th width="7%">제품번호</th>
                            <th width="8%">상태</th>
                            <th width="10%">카테고리</th>
                            <th width="27%">상품명</th>
                            <th width="10%">제조사</th>
                            <th width="12%">판매가</th>
                            <th width="7%">재고</th>
                            <th width="10%">등록일</th>
                            <th width="9%">상세보기</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        if (pbar.isEmpty()) {
                    %>
                        <tr>
                            <td colspan="9" class="empty-row">조건에 맞는 등록된 상품이 없습니다.</td>
                        </tr>
                    <%
                        } else {
                            for (ProductBean pb : pbar) {
                                String stat = (pb.getProd_stat() != null) ? pb.getProd_stat() : "판매중";
                                String badgeClass = "status-orange";
                                if ("판매중".equals(stat)) {
                                    badgeClass = "status-green";
                                } else if ("입고대기".equals(stat)) {
                                    badgeClass = "status-blue";
                                } else if ("숨김".equals(stat)) {
                                    badgeClass = "status-gray";
                                }
                    %>
                        <tr>
                            <td><%=pb.getProd_num()%></td>
                            <td><span class="status-badge <%=badgeClass%>"><%=stat%></span></td>
                            <td><%=pb.getCategory_code()%></td>
                            <td class="td-left"><%=pb.getProd_name()%></td>
                            <td><%=pb.getCompany()%></td>
                            <td><%=df.format(pb.getPrice())%>원</td>
                            <td><%=df.format(pb.getStock())%>개</td>
                            <td><%= (pb.getProd_date() != null) ? pb.getProd_date() : "-" %></td>
                            <td>
                                <button type="button" class="btn-detail"
                                        onclick="location.href='<%=request.getContextPath()%>/admin/product_detail.jsp?prod_num=<%=pb.getProd_num()%>&pageNum=<%=currentPage%>'">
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
                        <a class="page-link" href="admin_main.jsp?pageNum=<%=startPage - pageBlock%><%=queryParams%>">이전</a>
                    <% } %>

                    <% for (int i = startPage; i <= endPage; i++) { %>
                        <a class="page-link <%= (i == currentPage) ? "active" : "" %>"
                           href="admin_main.jsp?pageNum=<%=i%><%=queryParams%>"><%=i%></a>
                    <% } %>

                    <% if (endPage < pageCount) { %>
                        <a class="page-link" href="admin_main.jsp?pageNum=<%=startPage + pageBlock%><%=queryParams%>">다음</a>
                    <% } %>
                </div>
                <%
                    }
                %>
            </div>

        </div>
    </main>
</div>



</body>
</html>