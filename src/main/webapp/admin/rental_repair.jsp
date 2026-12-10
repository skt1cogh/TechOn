<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="repair.RepairBean"%>
<%@page import="repair.RepairDao"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 구분 선택 ("수리" / "대여" / "대여상품")
    String category = request.getParameter("category");
    if (category == null || category.isEmpty()) category = "수리";

    boolean isRepair = "수리".equals(category);
    boolean isRental = "대여".equals(category);
    boolean isRentalProd = "대여상품".equals(category);
    if (!isRepair && !isRental && !isRentalProd) {
        category = "수리";
        isRepair = true;
    }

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

    // 3. 선택된 구분에 맞춰 DAO 조회
    String[] filterStatuses = isAllStatus ? null : statuses;
    int count = 0;
    ArrayList<RepairBean> repairList = new ArrayList<RepairBean>();
    ArrayList<RentalBean> rentalList = new ArrayList<RentalBean>();
    ArrayList<RentalBean> rentalProdList = new ArrayList<RentalBean>();

    if (isRepair) {
        RepairDao repairDao = RepairDao.getInstance();
        count = repairDao.countRepair(filterStatuses, searchType, keyword);
        if (count > 0) {
            repairList = repairDao.selectRepairPaging(startRow, endRow, filterStatuses, searchType, keyword);
        }
    } else if (isRental) {
        RentalDao rentalDao = RentalDao.getInstance();
        count = rentalDao.countRental(filterStatuses, searchType, keyword);
        if (count > 0) {
            rentalList = rentalDao.selectRentalPaging(startRow, endRow, filterStatuses, searchType, keyword);
        }
    } else {
        RentalDao rentalDao = RentalDao.getInstance();
        count = rentalDao.countRentalProduct(searchType, keyword);
        if (count > 0) { 
            rentalProdList = rentalDao.selectRentalProductPaging(startRow, endRow, searchType, keyword);
        }
    }

    // 4. 페이지 이동 시 검색 조건 유지용 쿼리스트링
    StringBuilder qs = new StringBuilder();
    qs.append("&category=").append(URLEncoder.encode(category, "UTF-8"));
    if (!isRentalProd && !isAllStatus) {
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

    String pageTitle = isRepair ? "수리 신청 관리" : (isRental ? "대여 신청 관리" : "대여 상품 등록");
    DecimalFormat df = new DecimalFormat("#,###");
%>

<title>TechOn - 수리/렌탈 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">

    <main class="admin-main">

        <!-- 상단 수리/대여/대여상품 선택 바 -->
        <div class="sub-select-bar">
            <form action="rental_repair.jsp" method="get" class="sub-select-wrap">
                <span class="sub-select-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="4" y="4" width="16" height="16" rx="2"/>
                        <path d="M9 9h6M9 13h6M9 17h4"/>
                    </svg>
                </span>
                <select name="category" onchange="this.form.submit()">
                    <option value="수리" <%= isRepair ? "selected" : "" %>>수리 신청 관리</option>
                    <option value="대여" <%= isRental ? "selected" : "" %>>대여 신청 관리</option>
                    <option value="대여상품" <%= isRentalProd ? "selected" : "" %>>대여 상품 등록</option>
                </select>
                <button type="submit" class="sub-select-btn" aria-label="구분 이동">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <polyline points="6 9 12 15 18 9"/>
                    </svg>
                </button>
            </form>
        </div>

        <!-- 컨텐츠 본문 -->
        <div class="content-body">

            <div class="page-header">
                <h1 class="page-title"><%=pageTitle%></h1>
                <% if (isRentalProd) { %>
                    <button type="button" class="btn-primary"
                            onclick="location.href='<%=request.getContextPath()%>/admin/rental_insert.jsp'">
                        + 대여상품 등록
                    </button>
                <% } %>
            </div>

            <!-- 검색 필터 폼 -->
            <form action="rental_repair.jsp" method="get" class="search-box">
                <input type="hidden" name="category" value="<%=category%>">

                <% if (!isRentalProd) { %>
                <div class="search-row">
                    <div class="search-label">검색옵션</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" id="statusAll" name="status" value="ALL" <%= isAllStatus ? "checked" : "" %>> 전체
                        </label>
                        <% if (isRepair) { %>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="접수대기" <%= (!isAllStatus && statusList.contains("접수대기")) ? "checked" : "" %>> 접수대기
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="검토중" <%= (!isAllStatus && statusList.contains("검토중")) ? "checked" : "" %>> 검토중
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="수리중" <%= (!isAllStatus && statusList.contains("수리중")) ? "checked" : "" %>> 수리중
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="수리완료" <%= (!isAllStatus && statusList.contains("수리완료")) ? "checked" : "" %>> 수리완료
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="취소" <%= (!isAllStatus && statusList.contains("취소")) ? "checked" : "" %>> 취소
                            </label>
                        <% } else { %>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="신청완료" <%= (!isAllStatus && statusList.contains("신청완료")) ? "checked" : "" %>> 신청완료
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="대여중" <%= (!isAllStatus && statusList.contains("대여중")) ? "checked" : "" %>> 대여중
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="반납완료" <%= (!isAllStatus && statusList.contains("반납완료")) ? "checked" : "" %>> 반납완료
                            </label>
                            <label class="checkbox-item">
                                <input type="checkbox" class="statusItem" name="status" value="취소" <%= (!isAllStatus && statusList.contains("취소")) ? "checked" : "" %>> 취소
                            </label>
                        <% } %>
                    </div>
                </div>
                <% } %>

                <div class="search-row">
                    <div class="search-label"><%= isRentalProd ? "검색명" : "기기 / 검색어" %></div>
                    <div class="search-input-wrap">
                        <% if (isRentalProd) { %>
                            <select name="searchType" class="search-select">
                                <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체</option>
                                <option value="model" <%= "model".equals(searchType) ? "selected" : "" %>>모델명</option>
                                <option value="category" <%= "category".equals(searchType) ? "selected" : "" %>>카테고리</option>
                                <option value="pnum" <%= "pnum".equals(searchType) ? "selected" : "" %>>상품번호</option>
                            </select>
                            <input type="text" name="keyword" class="search-input" value="<%=keyword%>" placeholder="모델명, 카테고리, 상품번호를 입력해주세요.">
                        <% } else { %>
                            <select name="searchType" class="search-select">
                                <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체</option>
                                <option value="PC" <%= "PC".equals(searchType) ? "selected" : "" %>>PC</option>
                                <option value="가전제품" <%= "가전제품".equals(searchType) ? "selected" : "" %>>가전제품</option>
                                <option value="모바일" <%= "모바일".equals(searchType) ? "selected" : "" %>>모바일</option>
                            </select>
                            <input type="text" name="keyword" class="search-input" value="<%=keyword%>" placeholder="모델명, 내용, 번호를 입력해주세요.">
                        <% } %>
                        <button type="submit" class="btn-search">검색</button>
                    </div>
                </div>
            </form>

            <!-- 전체 건수 -->
            <div class="table-info">전체 <%=df.format(count)%>건</div>

            <!-- 데이터 테이블 -->
            <div class="table-card">
                <table class="admin-table">
                    <% if (isRepair) { %>
                        <!-- ==================== 1. 수리 테이블 ==================== -->
                        <thead>
                            <tr>
                                <th width="7%">수리번호</th>
                                <th width="9%">상태</th>
                                <th width="9%">기기분류</th>
                                <th width="22%">모델명</th>
                                <th width="8%">회원번호</th>
                                <th width="9%">수리방식</th>
                                <th width="11%">수리비용</th>
                                <th width="11%">신청일</th>
                                <th width="10%">상세보기</th>
                            </tr>
                        </thead>
                        <tbody>
                        <%
                            if (repairList.isEmpty()) {
                        %>
                            <tr>
                                <td colspan="9" class="empty-row">조건에 맞는 수리 신청 내역이 없습니다.</td>
                            </tr>
                        <%
                            } else {
                                for (RepairBean rb : repairList) {
                                    String stat = (rb.getRepair_status() != null) ? rb.getRepair_status() : "접수대기";
                                    String badgeClass = "status-orange";
                                    if ("수리중".equals(stat)) badgeClass = "status-blue";
                                    else if ("수리완료".equals(stat)) badgeClass = "status-green";
                                    else if ("취소".equals(stat)) badgeClass = "status-gray";
                        %>
                            <tr>
                                <td><%=rb.getRepair_num()%></td>
                                <td><span class="status-badge <%=badgeClass%>"><%=stat%></span></td>
                                <td><%=rb.getRepair_category()%></td>
                                <td class="td-left"><%=rb.getModel_name()%></td>
                                <td><%=rb.getMem_num()%></td>
                                <td><%=rb.getRepair_method()%></td>
                                <td><%= (rb.getRepair_cost() == 0) ? "견적대기" : df.format(rb.getRepair_cost()) + "원" %></td>
                                <td><%=rb.getReg_date()%></td>
                                <td>
                                    <button type="button" class="btn-detail"
                                            onclick="location.href='<%=request.getContextPath()%>/admin/repair_detail.jsp?repair_num=<%=rb.getRepair_num()%>&pageNum=<%=currentPage%>'">
                                        상세보기
                                    </button>
                                </td>
                            </tr>
                        <%
                                }
                            }
                        %>
                        </tbody>

                    <% } else if (isRental) { %>
                        <!-- ==================== 2. 대여 신청 테이블 ==================== -->
                        <thead>
                            <tr>
                                <th width="7%">대여번호</th>
                                <th width="9%">상태</th>
                                <th width="9%">대여상품번호</th>
                                <th width="20%">요청사항</th>
                                <th width="8%">회원번호</th>
                                <th width="9%">대여방식</th>
                                <th width="10%">대여비</th>
                                <th width="13%">대여기간</th>
                                <th width="8%">신청일</th>
                                <th width="7%">관리</th>
                            </tr>
                        </thead>
                        <tbody>
                        <%
                            if (rentalList.isEmpty()) {
                        %>
                            <tr>
                                <td colspan="10" class="empty-row">조건에 맞는 대여 신청 내역이 없습니다.</td>
                            </tr>
                        <%
                            } else {
                                for (RentalBean rnb : rentalList) {
                                    String stat = (rnb.getRental_status() != null) ? rnb.getRental_status() : "신청완료";
                                    String badgeClass = "status-orange";
                                    if ("대여중".equals(stat)) badgeClass = "status-blue";
                                    else if ("반납완료".equals(stat)) badgeClass = "status-green";
                                    else if ("취소".equals(stat)) badgeClass = "status-gray";
                        %>
                            <tr>
                                <td><%=rnb.getRental_num()%></td>
                                <td><span class="status-badge <%=badgeClass%>"><%=stat%></span></td>
                                <td><%=rnb.getRental_prod_num()%></td>
                                <td class="td-left"><%= (rnb.getRental_note() != null) ? rnb.getRental_note() : "-" %></td>
                                <td><%=rnb.getMem_num()%></td>
                                <td><%=rnb.getRental_method()%></td>
                                <td><%=df.format(rnb.getRental_cost())%>원</td>
                                <td><%=rnb.getStart_date()%> ~ <%=rnb.getEnd_date()%></td>
                                <td><%=rnb.getReg_date()%></td>
                                <td>
                                    <button type="button" class="btn-detail"
                                            onclick="location.href='<%=request.getContextPath()%>/admin/rental_detail.jsp?rental_num=<%=rnb.getRental_num()%>&pageNum=<%=currentPage%>'">
                                        상세보기
                                    </button>
                                </td>
                            </tr>
                        <%
                                }
                            }
                        %>
                        </tbody>

                    <% } else { %>
                        <!-- ==================== 3. 대여 상품 테이블 (RENTAL_PRODUCT) ==================== -->
                        <thead>
                            <tr>
                                <th width="9%">상품번호</th>
                                <th width="10%">이미지</th>
                                <th width="12%">카테고리</th>
                                <th width="22%">모델명</th>
                                <th width="13%">일일 대여료</th>
                                <th width="24%">상세설명</th>
                                <th width="10%">관리</th>
                            </tr>
                        </thead>
                        <tbody>
                        <%
                            if (rentalProdList.isEmpty()) {
                        %>
                            <tr>
                                <td colspan="7" class="empty-row">등록된 대여 상품이 없습니다.</td>
                            </tr>
                        <%
                            } else {
                                for (RentalBean rpb : rentalProdList) {
                                    String detailText = (rpb.getRental_detail() != null) ? rpb.getRental_detail() : "-";
                                    if (detailText.length() > 35) {
                                        detailText = detailText.substring(0, 35) + "...";
                                    }
                        %>
                            <tr>
                                <td><%=rpb.getRental_prod_num()%></td>
                                <td>
                                    <% if (rpb.getRental_img() != null && !rpb.getRental_img().trim().isEmpty()) { %>
                                        <img src="<%=request.getContextPath()%>/images/<%=rpb.getRental_img()%>"
                                             alt="상품이미지" width="44" height="44" style="object-fit: cover; border-radius: 4px;">
                                    <% } else { %>
                                        -
                                    <% } %>
                                </td>
                                <td><%=rpb.getCategory_code()%></td>
                                <td class="td-left"><%=rpb.getModel_name()%></td>
                                <td><%=df.format(rpb.getDay_price())%>원</td>
                                <td class="td-left"><%=detailText%></td>
                                <td>
                                    <button type="button" class="btn-detail"
                                            onclick="location.href='<%=request.getContextPath()%>/admin/rental_prod_detail.jsp?rental_prod_num=<%=rpb.getRental_prod_num()%>&pageNum=<%=currentPage%>'">
                                        상세보기
                                    </button>
                                </td>
                            </tr>
                        <%
                                }
                            }
                        %>
                        </tbody>
                    <% } %>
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
                        <a class="page-link" href="rental_repair.jsp?pageNum=<%=startPage - pageBlock%><%=queryParams%>">이전</a>
                    <% } %>

                    <% for (int i = startPage; i <= endPage; i++) { %>
                        <a class="page-link <%= (i == currentPage) ? "active" : "" %>"
                           href="rental_repair.jsp?pageNum=<%=i%><%=queryParams%>"><%=i%></a>
                    <% } %>

                    <% if (endPage < pageCount) { %>
                        <a class="page-link" href="rental_repair.jsp?pageNum=<%=startPage + pageBlock%><%=queryParams%>">다음</a>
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
const statusAll = document.getElementById("statusAll");
const statusItems = document.querySelectorAll(".statusItem");

if (statusAll) {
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
}
</script>

</body>
</html>