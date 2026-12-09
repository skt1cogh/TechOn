<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="product.SpecConfig"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 파라미터 수신 및 유효성 체크
    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    int rental_prod_num = 0;
    try {
        rental_prod_num = Integer.parseInt(request.getParameter("rental_prod_num"));
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='rental_repair.jsp';</script>");
        return;
    }

    // 2. 렌탈 상품 단건 조회
    RentalDao rdao = RentalDao.getInstance();
    RentalBean rb = rdao.selectRentalProductByNum(rental_prod_num);
    if (rb == null) {
        out.println("<script>alert('존재하지 않는 렌탈 상품입니다.'); location.href='rental_repair.jsp?pageNum=" + pageNum + "';</script>");
        return;
    }

    // 3. SpecConfig 코드 -> 한글 표시명 매핑
    Map<String, String> cateLabelMap = new HashMap<String, String>();
    cateLabelMap.put("cpu", "CPU");
    cateLabelMap.put("mainboard", "메인보드");
    cateLabelMap.put("ram", "메모리 (RAM)");
    cateLabelMap.put("ssd", "SSD");
    cateLabelMap.put("hdd", "HDD");
    cateLabelMap.put("gpu", "그래픽카드 (GPU)");
    cateLabelMap.put("power", "파워");
    cateLabelMap.put("monitor", "모니터");
    cateLabelMap.put("keyboard", "키보드");
    cateLabelMap.put("mouse", "마우스");
    cateLabelMap.put("washer", "세탁기");
    cateLabelMap.put("vacuum", "청소기");
    cateLabelMap.put("fridge", "냉장고");
    cateLabelMap.put("microwave", "전자레인지");
    cateLabelMap.put("tv", "TV");
    cateLabelMap.put("ricecooker", "밥솥");

    String[] topCategories = SpecConfig.getTop();

    // 4. Null 안전 처리
    String cate = (rb.getCategory_code() != null) ? rb.getCategory_code().trim() : "";
    String rentalImg = (rb.getRental_img() != null) ? rb.getRental_img().trim() : "";
    boolean hasImg = !rentalImg.isEmpty();
    String rentalDetail = (rb.getRental_detail() != null) ? rb.getRental_detail() : "";
%>

<title>TechOn - 렌탈 상품 상세 / 수정</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">렌탈 상품 상세 / 수정</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="rental_updatePro.jsp" method="post" enctype="multipart/form-data" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">
                    <input type="hidden" name="old_img" value="<%=rentalImg%>">

                    <div class="detail-top-grid">

                        <div class="img-section">
                            <div class="img-preview-box">
                                <img id="previewImg"
                                     src="<%= hasImg ? request.getContextPath() + "/images/" + rentalImg : "" %>"
                                     alt="렌탈 상품 이미지"
                                     style="<%= hasImg ? "display: block;" : "display: none;" %>">
                                <div id="imgPlaceholder"
                                     class="img-placeholder"
                                     style="<%= hasImg ? "display: none;" : "display: block;" %>">
                                    등록된 상품 이미지가 없습니다.
                                </div>
                            </div>

                            <label for="rentalImgInput" class="file-upload-label">이미지 변경</label>
                            <input type="file" id="rentalImgInput" name="rental_img" accept="image/*" style="display: none;">
                            <div id="fileNameText" class="file-name-text">
                                기존 파일: <%= hasImg ? rentalImg : "없음" %>
                            </div>
                        </div>

                        <div class="info-grid">
                            <div class="form-group">
                                <label class="form-label">렌탈 제품번호</label>
                                <input type="text" name="rental_prod_num" class="form-control" value="<%=rb.getRental_prod_num()%>" readonly>
                            </div>

                            <div class="form-group">
                                <label class="form-label">카테고리<span class="req">*</span></label>
                                <select name="category_code" class="form-control" autocomplete="off" required>
                                    <%
                                        boolean cateMatched = false;
                                        for (String top : topCategories) {
                                            String[] mids = SpecConfig.getMiddle(top);
                                            if (mids.length == 0) continue;
                                    %>
                                    <optgroup label="<%=top%>">
                                        <%
                                            for (String code : mids) {
                                                boolean isSelected = code.equalsIgnoreCase(cate);
                                                if (isSelected) cateMatched = true;
                                                String label = cateLabelMap.getOrDefault(code, code);
                                        %>
                                        <option value="<%=code%>" <%= isSelected ? "selected" : "" %>><%=label%></option>
                                        <%
                                            }
                                        %>
                                    </optgroup>
                                    <%
                                        }
                                        // 렌탈 전용 카테고리 코드(노트북, 태블릿 등)가 들어와도 기존 값 유지
                                        if (!cate.isEmpty() && !cateMatched) {
                                    %>
                                    <optgroup label="기타">
                                        <option value="<%=cate%>" selected><%=cate%></option>
                                    </optgroup>
                                    <%
                                        }
                                    %>
                                </select>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">모델명<span class="req">*</span></label>
                                <input type="text" name="model_name" class="form-control" value="<%=rb.getModel_name()%>" placeholder="모델명을 입력하세요." required>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">일일 대여료<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="day_price" class="form-control" value="<%=rb.getDay_price()%>" min="0" required>
                                    <span class="input-unit">원</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">렌탈 상세 설명 (rental_detail)<span class="req">*</span></label>
                            <textarea name="rental_detail" class="form-textarea" placeholder="렌탈 상품의 상세 스펙 및 안내사항을 입력하세요." required><%=rentalDetail%></textarea>
                        </div>
                    </div>

                    <div class="form-footer">
                        <button type="button" class="btn-danger" onclick="deleteRentalProduct()">상품 삭제</button>
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">수정 완료</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

<script>
const rentalImgInput = document.getElementById("rentalImgInput");
const previewImg = document.getElementById("previewImg");
const imgPlaceholder = document.getElementById("imgPlaceholder");
const fileNameText = document.getElementById("fileNameText");

rentalImgInput.addEventListener("change", function(e) {
    const file = e.target.files[0];
    if (!file) return;

    fileNameText.textContent = "선택된 파일: " + file.name;

    const reader = new FileReader();
    reader.onload = function(event) {
        previewImg.src = event.target.result;
        previewImg.style.display = "block";
        imgPlaceholder.style.display = "none";
    };
    reader.readAsDataURL(file);
});

function deleteRentalProduct() {
    if (confirm("정말 이 렌탈 상품을 삭제하시겠습니까?")) {
        location.href = "rental_deletePro.jsp?rental_prod_num=<%=rb.getRental_prod_num()%>&pageNum=<%=pageNum%>";
    }
}
</script>

</body>
</html>