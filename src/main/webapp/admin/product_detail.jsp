<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="product.SpecConfig"%>
<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 파라미터 수신 및 유효성 체크
    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    int prod_num = 0;
    try {
        prod_num = Integer.parseInt(request.getParameter("prod_num"));
    } catch (Exception e) {
        out.println("<script>alert('잘못된 접근입니다.'); location.href='admin_main.jsp';</script>");
        return;
    }

    // 2. 상품 단건 조회
    ProductDao pdao = ProductDao.getInstance();
    ProductBean pb = pdao.selectProductByNum(prod_num);
    if (pb == null) {
        out.println("<script>alert('존재하지 않는 상품입니다.'); location.href='admin_main.jsp?pageNum=" + pageNum + "';</script>");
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
    cateLabelMap.put("phone", "스마트폰");
    cateLabelMap.put("tablet", "태블릿");
    cateLabelMap.put("smartwatch", "스마트워치");
    cateLabelMap.put("laptop", "노트북");
    cateLabelMap.put("earbuds", "이어폰 / 헤드폰");
    
    String[] topCategories = SpecConfig.getTop();

    // 4. Null 안전 처리
    String cate = (pb.getCategory_code() != null) ? pb.getCategory_code().trim() : "";
    String stat = (pb.getProd_stat() != null) ? pb.getProd_stat().trim() : "판매중";
    String prodImg = (pb.getProd_img() != null) ? pb.getProd_img().trim() : "";
    boolean hasImg = !prodImg.isEmpty();
    String prodDate = (pb.getProd_date() != null) ? pb.getProd_date().toString() : "-";
    String specDetail = (pb.getSpec_detail() != null) ? pb.getSpec_detail() : "";
%>

<title>TechOn - 상품 상세 / 수정</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">상품 상세 / 수정</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/admin_main.jsp?pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="product_updatePro.jsp" method="post" enctype="multipart/form-data" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">
                    <input type="hidden" name="old_img" value="<%=prodImg%>">

                    <div class="detail-top-grid">

                        <div class="img-section">
                            <div class="img-preview-box">
                                <img id="previewImg"
                                     src="<%= hasImg ? request.getContextPath() + "/images/" + prodImg : "" %>"
                                     alt="상품 이미지"
                                     style="<%= hasImg ? "display: block;" : "display: none;" %>">
                                <div id="imgPlaceholder"
                                     class="img-placeholder"
                                     style="<%= hasImg ? "display: none;" : "display: block;" %>">
                                    등록된 상품 이미지가 없습니다.
                                </div>
                            </div>

                            <label for="prodImgInput" class="file-upload-label">이미지 변경</label>
                            <input type="file" id="prodImgInput" name="prod_img" accept="image/*" style="display: none;">
                            <div id="fileNameText" class="file-name-text">
                                기존 파일: <%= hasImg ? prodImg : "없음" %>
                            </div>
                        </div>

                        <div class="info-grid">
                            <div class="form-group">
                                <label class="form-label">제품번호</label>
                                <input type="text" name="prod_num" class="form-control" value="<%=pb.getProd_num()%>" readonly>
                            </div>

                            <div class="form-group">
                                <label class="form-label">등록일</label>
                                <input type="text" class="form-control" value="<%=prodDate%>" readonly>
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

                            <div class="form-group">
                                <label class="form-label">판매 상태<span class="req">*</span></label>
                                <select name="prod_stat" class="form-control" autocomplete="off" required>
                                    <option value="판매중" <%= "판매중".equals(stat) ? "selected" : "" %>>판매중</option>
                                    <option value="품절" <%= "품절".equals(stat) ? "selected" : "" %>>품절</option>
                                    <option value="입고대기" <%= "입고대기".equals(stat) ? "selected" : "" %>>입고대기</option>
                                    <option value="숨김" <%= "숨김".equals(stat) ? "selected" : "" %>>숨김</option>
                                </select>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">상품명<span class="req">*</span></label>
                                <input type="text" name="prod_name" class="form-control" value="<%=pb.getProd_name()%>" placeholder="상품명을 입력하세요." required>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">제조사<span class="req">*</span></label>
                                <input type="text" name="company" class="form-control" value="<%=pb.getCompany()%>" placeholder="제조사를 입력하세요." required>
                            </div>

                            <div class="form-group">
                                <label class="form-label">판매가<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="price" class="form-control" value="<%=pb.getPrice()%>" min="0" required>
                                    <span class="input-unit">원</span>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">재고 수량<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="stock" class="form-control" value="<%=pb.getStock()%>" min="0" required>
                                    <span class="input-unit">개</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">상세 스펙 (spec_detail)</label>
                            <textarea name="spec_detail" class="form-textarea" placeholder="상품의 상세 스펙 및 설명을 입력하세요."><%=specDetail%></textarea>
                        </div>
                    </div>

                    <div class="form-footer">
                        <button type="button" class="btn-danger" onclick="deleteProduct()">상품 삭제</button>
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/admin_main.jsp?pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">수정 완료</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

<script>
const prodImgInput = document.getElementById("prodImgInput");
const previewImg = document.getElementById("previewImg");
const imgPlaceholder = document.getElementById("imgPlaceholder");
const fileNameText = document.getElementById("fileNameText");

prodImgInput.addEventListener("change", function(e) {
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

function deleteProduct() {
    if (confirm("정말 이 상품을 삭제하시겠습니까?")) {
        location.href = "product_deletePro.jsp?prod_num=<%=pb.getProd_num()%>&pageNum=<%=pageNum%>";
    }
}
</script>

</body>
</html>