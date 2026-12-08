<%@page import="product.ProductBean"%>
<%@page import="product.ProductDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
     int prod_num = Integer.parseInt(request.getParameter("prod_num"));
		String pageNum = request.getParameter("pageNum");
		if (pageNum == null || pageNum.isEmpty()) {
    	pageNum = "1";
		}
		ProductDao pdao = ProductDao.getInstance();
     	ProductBean pb = pdao.selectProductByNum(prod_num);
%>

<title>TechOn - 상품 상세 / 수정</title> 

<%@ include file="admin_header.jsp" %>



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

					                        <%
					    String prodImg = pb.getProd_img();
					    boolean hasImg = (prodImg != null && !prodImg.trim().isEmpty());
					%>
					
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

                        <!-- 상품 기본 정보 입력칸 -->
                        <div class="info-grid">
                            <div class="form-group">
                                <label class="form-label">제품번호</label>
                                <input type="text" name="prod_num" class="form-control" value="<%=pb.getProd_num() %>" readonly>
                                <input type="hidden" name="pageNum" class="form-control" value="<%=pageNum %>" readonly>
                            </div>

                            <div class="form-group">
                                <label class="form-label">등록일</label> 
                                <input type="text" class="form-control" value="<%=pb.getProd_date() %>" readonly>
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