<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
     int prod_num = Integer.parseInt(request.getParameter("prod_num"));
     int page_num = Integer.parseInt(request.getParameter("page_Num"));
     ProductDao pdao = ProductDao.getInstance();
     ProductBean pb = pdao.selectProductByNum(prod_num);
%>

<title>TechOn - 상품 상세 / 수정</title> 

<%@ include file="admin_header.jsp" %>

<style>
.detail-wrap {
    max-width: 1080px;
    margin: 0 auto;
}

/* 상단 버튼 묶음 */
.header-actions {
    display: flex;
    gap: 8px;
}

.btn-outline {
    padding: 9px 18px;
    background-color: #ffffff;
    color: #374151;
    border: 1px solid #d1d5db;
    border-radius: 4px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
}

.btn-outline:hover {
    background-color: #f9fafb;
}

.btn-danger {
    padding: 10px 22px;
    background-color: #ffffff;
    color: #ef4444;
    border: 1px solid #ef4444;
    border-radius: 4px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
}

.btn-danger:hover {
    background-color: #fef2f2;
}

/* 메인 카드 */
.detail-card {
    background-color: #ffffff;
    border: 1px solid #e5e8f0;
    border-radius: 6px;
    padding: 28px 32px;
}

/* 상단 2단 레이아웃 (좌: 이미지 / 우: 기본 정보) */
.detail-top-grid {
    display: grid;
    grid-template-columns: 300px 1fr;
    gap: 32px;
    padding-bottom: 24px;
    border-bottom: 1px solid #eef1f6;
}

/* 이미지 영역 */
.img-section {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.img-preview-box {
    width: 100%;
    height: 300px;
    border: 1px solid #e5e8f0;
    border-radius: 6px;
    background-color: #f8fafc;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    position: relative;
}

.img-preview-box img {
    max-width: 100%;
    max-height: 100%;
    object-fit: contain;
}

.img-placeholder {
    color: #9ca3af;
    font-size: 13px;
    text-align: center;
}

.file-upload-label {
    display: block;
    width: 100%;
    padding: 10px 0;
    text-align: center;
    background-color: #eef4ff;
    color: #1668ff;
    border: 1px dashed #93c5fd;
    border-radius: 4px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
}

.file-upload-label:hover {
    background-color: #dce8ff;
}

.file-name-text {
    font-size: 12px;
    color: #6b7280;
    text-align: center;
    word-break: break-all;
}

/* 우측 폼 필드 그리드 */
.info-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px 20px;
    align-content: start;
}

.form-group {
    display: flex;
    flex-direction: column;
    gap: 6px;
}

.form-group.full {
    grid-column: 1 / -1;
}

.form-label {
    font-size: 13px;
    font-weight: 700;
    color: #374151;
}

.form-label .req {
    color: #ef4444;
    margin-left: 2px;
}

.form-control {
    width: 100%;
    height: 40px;
    padding: 0 12px;
    border: 1px solid #d1d5db;
    border-radius: 4px;
    font-size: 13px;
    color: #111827;
    background-color: #ffffff;
    outline: none;
    transition: border-color 0.2s;
}

.form-control:focus {
    border-color: #1668ff;
}

.form-control[readonly] {
    background-color: #f3f4f6;
    color: #6b7280;
    cursor: default;
}

/* 가격 / 재고 단위 표시 */
.input-unit-wrap {
    position: relative;
    display: flex;
    align-items: center;
}

.input-unit-wrap .form-control {
    padding-right: 36px;
}

.input-unit {
    position: absolute;
    right: 12px;
    font-size: 13px;
    color: #6b7280;
    pointer-events: none;
}

/* 하단 상세 스펙 영역 */
.detail-bottom {
    padding-top: 24px;
}

.form-textarea {
    width: 100%;
    min-height: 180px;
    padding: 12px 14px;
    border: 1px solid #d1d5db;
    border-radius: 4px;
    font-size: 13px;
    line-height: 1.6;
    color: #111827;
    resize: vertical;
    outline: none;
}

.form-textarea:focus {
    border-color: #1668ff;
}

/* 최하단 액션 버튼 바 */
.form-footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 24px;
    padding-top: 20px;
    border-top: 1px solid #eef1f6;
}

.footer-right {
    display: flex;
    gap: 10px;
}
</style>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <!-- 상단 제목 & 목록 버튼 -->
                <div class="page-header">
                    <h1 class="page-title">상품 상세 / 수정</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/admin_main.jsp'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <!-- 상품 수정 폼 (파일 업로드 포함) -->
                <form action="product_updatePro.jsp" method="post" enctype="multipart/form-data" class="detail-card">

                    <!-- 기존 이미지 파일명 유지용 hidden -->
                    <input type="hidden" name="old_img" value="sample.jpg">

                    <!-- 상단: 좌측 이미지 + 우측 상품 기본정보 -->
                    <div class="detail-top-grid">

                        <!-- 이미지 미리보기 & 변경 -->
                        <div class="img-section">
                            <div class="img-preview-box">
                                <!-- TODO: pb.getProd_img() 경로로 src 연결 -->
                                <img id="previewImg" src="" alt="상품 이미지" style="display: none;">
                                <div id="imgPlaceholder" class="img-placeholder">등록된 상품 이미지가 없습니다.</div>
                            </div>

                            <label for="prodImgInput" class="file-upload-label">이미지 변경</label>
                            <input type="file" id="prodImgInput" name="prod_img" accept="image/*" style="display: none;">
                            <div id="fileNameText" class="file-name-text">기존 파일: 없음</div>
                        </div>

                        <!-- 상품 기본 정보 입력칸 -->
                        <div class="info-grid">
                            <div class="form-group">
                                <label class="form-label">제품번호</label>
                                <input type="text" name="prod_num" class="form-control" value="1" readonly>
                            </div>

                            <div class="form-group">
                                <label class="form-label">등록일</label>
                                <input type="text" class="form-control" value="2026-12-08" readonly>
                            </div>

                            <div class="form-group">
                            <%
                            String cate = pb.getCategory_code();
                            %>
				    <label class="form-label">카테고리<span class="req">*</span></label>
				    <select name="category_code" class="form-control" required>
				        <option value="cpu" <%= "cpu".equalsIgnoreCase(cate) ? "selected" : "" %>>CPU</option>
				        <option value="gpu" <%= "gpu".equalsIgnoreCase(cate) ? "selected" : "" %>>그래픽카드 (GPU)</option>
				        <option value="ram" <%= "ram".equalsIgnoreCase(cate) ? "selected" : "" %>>메모리 (RAM)</option>
				        <option value="mainboard" <%= "mainboard".equalsIgnoreCase(cate) ? "selected" : "" %>>메인보드</option>
				        <option value="ssd" <%= "ssd".equalsIgnoreCase(cate) ? "selected" : "" %>>SSD</option>
				        <option value="hdd" <%= "hdd".equalsIgnoreCase(cate) ? "selected" : "" %>>HDD</option>
				        <option value="power" <%= "power".equalsIgnoreCase(cate) ? "selected" : "" %>>파워</option>
				        <option value="case" <%= "case".equalsIgnoreCase(cate) ? "selected" : "" %>>케이스 / 쿨러</option>
				    </select>
					</div>
							<%
							String stat = pb.getProd_stat();
							
							%>
                            <div class="form-group">
                                <label class="form-label">판매 상태<span class="req">*</span></label>
                                <select name="prod_stat" class="form-control" required>
                        <option value="판매중" <%= "판매중".equalsIgnoreCase(stat) ? "selected" : "" %>>판매중</option>
				        <option value="품절" <%= "품절".equalsIgnoreCase(stat) ? "selected" : "" %>>품절</option>
				        <option value="입고대기" <%= "입고대기".equalsIgnoreCase(stat) ? "selected" : "" %>>입고대기</option>
				        <option value="숨김" <%= "숨김".equalsIgnoreCase(stat) ? "selected" : "" %>>숨김</option>
                                </select>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">상품명<span class="req">*</span></label>
                                <input type="text" name="prod_name" class="form-control" value="<%=pb.getProd_name() %>" placeholder="상품명을 입력하세요." required>
                            </div>

                            <div class="form-group full">
                                <label class="form-label">제조사<span class="req">*</span></label>
                                <input type="text" name="company" class="form-control" value="<%=pb.getCompany() %>" placeholder="제조사를 입력하세요." required>
                            </div>

                            <div class="form-group">
                                <label class="form-label">판매가<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="price" class="form-control" value="<%=pb.getPrice() %>" min="0" required>
                                    <span class="input-unit">원</span>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">재고 수량<span class="req">*</span></label>
                                <div class="input-unit-wrap">
                                    <input type="number" name="stock" class="form-control" value="<%=pb.getStock() %>" min="0" required>
                                    <span class="input-unit">개</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 하단: 상세 스펙 -->
                    <div class="detail-bottom">
                        <div class="form-group">
                            <label class="form-label">상세 스펙 (spec_detail)</label>
                            <textarea name="spec_detail" class="form-textarea" placeholder="상품의 상세 스펙 및 설명을 입력하세요."><%=pb.getSpec_detail()%></textarea>
                        </div>
                    </div>

                    <!-- 하단 버튼 바 -->
                    <div class="form-footer">
                        <button type="button" class="btn-danger" onclick="deleteProduct()">상품 삭제</button>
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/admin_main.jsp'">취소</button>
                            <button type="submit" class="btn-primary">수정 완료</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

<script>
// 새 이미지 선택 시 즉시 미리보기 반영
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

// 상품 삭제 확인
function deleteProduct() {
    if (confirm("정말 이 상품을 삭제하시겠습니까?")) {
        // TODO: 조회한 prod_num 값 연결
        location.href = "product_deletePro.jsp?prod_num=1";
    }
}
</script>

</body>
</html>