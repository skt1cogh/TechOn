<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="product.SpecConfig"%>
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

    String encCate = URLEncoder.encode("대여상품", "UTF-8");

    int rental_prod_num = 0;
    try {
        rental_prod_num = Integer.parseInt(request.getParameter("rental_prod_num").trim());
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='rental_repair.jsp?category=" + encCate + "';</script>");
        return;
    }

    RentalDao rdao = RentalDao.getInstance();
    RentalBean rpb = rdao.selectRentalProductByNum(rental_prod_num);
    if (rpb == null) {
        out.println("<script>alert('존재하지 않는 대여 물품입니다.'); location.href='rental_repair.jsp?category=" + encCate + "&pageNum=" + pageNum + "';</script>");
        return;
    }

    // SpecConfig 코드 -> 한글 표시명 매핑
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

    String cate = (rpb.getCategory_code() != null) ? rpb.getCategory_code().trim() : "";
    String rentalImg = (rpb.getRental_img() != null) ? rpb.getRental_img().trim() : "";
    boolean hasImg = !rentalImg.isEmpty();
    String rentalDetail = (rpb.getRental_detail() != null) ? rpb.getRental_detail() : "";
%>

<title>TechOn - 대여 물품 상세 / 수정</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">대여 물품 상세 / 수정</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=대여상품&pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="rental_prod_updatePro.jsp" method="post" enctype="multipart/form-data" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">
                    <input type="hidden" name="old_img" value="<%=rentalImg%>">

                    <div class="detail-top-grid">

                        <div class="img-section">
                            <div class="img-preview-box">
                                <img id="previewImg"
                                     src="<%= hasImg ? request.getContextPath() + "/images/" + rentalImg : "" %>"
                                     alt="대여 물품 이미지"
                                     style="<%= hasImg ? "display: block;" : "display: none;" %>">
                                <div id="imgPlaceholder"
                                     class="img-placeholder"
                                     style="<%= hasImg ? "display: none;" : "display: block;" %>">
                                    등록된 이미지가 없습니다.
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
                                <label class="form-label">대여상품번호</label>
                                <input type="text" name="rental_prod_num" class="form-control" value="<%=rpb.getRental_prod_num()%>" readonly>
                            </div>

                             <div class="form-group full">
                                <label class="form-label">카테고리<span class="req">*</span></label>
                                <input type="text" name="category_code" class="form-control" value="<%=rpb.getCategory_code()%>" placeholder="카테고리명을 입력하세요" required>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">모델명<span class="req">*</span></label>
                                <input type="text" name="model_name" class="form-control" value="<%=rpb.getModel_name()%>" placeholder="모델명을 입력하세요." required>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">일일 대여료<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="day_price" class="form-control" value="<%=rpb.getDay_price()%>" min="0" required>
                                    <span class="input-unit">원</span>
                                </div>
                            </div> 
                        </div>
                    </div>

                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">대여 물품 상세 설명<span class="req">*</span></label>
                            <textarea name="rental_detail" class="form-textarea" placeholder="상세 스펙 및 대여 안내사항을 입력하세요." required><%=rentalDetail%></textarea>
                        </div>
                    </div>

                    <div class="form-footer">
                        <button type="button" class="btn-danger" onclick="deleteRentalProd()">물품 삭제</button>
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/rental_repair.jsp?category=대여상품&pageNum=<%=pageNum%>'">취소</button>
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

function deleteRentalProd() {
    if (confirm("정말 이 대여 물품을 삭제하시겠습니까?")) {
        location.href = "rental_prod_deletePro.jsp?category=대여상품&rental_prod_num=<%=rpb.getRental_prod_num()%>&pageNum=<%=pageNum%>";
    }
}
</script>

</body>
</html>