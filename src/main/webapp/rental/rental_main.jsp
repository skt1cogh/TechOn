<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="rental.RentalBean,rental.RentalDao,java.util.ArrayList,java.text.DecimalFormat" %>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control", "no-store");
response.setHeader("X-Frame-Options", "DENY");
String ctx = request.getContextPath();
RentalBean currentMember = null;
RentalDao rdao = null;
try{
    rdao = RentalDao.getInstance();
    Object sessionNumber=session.getAttribute("mem_num");
    Object sessionId=session.getAttribute("mem_id");
    if(sessionNumber instanceof Integer && sessionId instanceof String){
        currentMember=rdao.getMember((String)sessionId);
        if(currentMember!=null && currentMember.getMem_num()!=((Integer)sessionNumber).intValue()){
            currentMember=null;
        }
    }
    if(currentMember==null || !"USER".equals(currentMember.getRole())){
        response.setStatus(403);
        out.print("회원정보를 확인해 주세요.");
        return;
    }
}catch(Exception e){
    response.setStatus(503);
    out.print("대여 서비스를 이용할 수 없습니다.");
    return;
}
String csrfToken = (String)session.getAttribute("rentalCsrfToken");
if(csrfToken==null){
    csrfToken = java.util.UUID.randomUUID().toString();
    session.setAttribute("rentalCsrfToken",csrfToken);
}
if("POST".equals(request.getMethod()) && !csrfToken.equals(request.getParameter("csrf"))){
    response.setStatus(403);
    out.print("화면을 다시 열어 주세요.");
    return;
}
DecimalFormat df = new DecimalFormat("#,##0");
%>
<%
ArrayList<RentalBean> products = new ArrayList<RentalBean>();
ArrayList<String> categories = new ArrayList<String>();
String pageMessage = (String)session.getAttribute("rentalMessage");
session.removeAttribute("rentalMessage");
try{
    products = rdao.getRentalProductList();
    for(int i=0; i<products.size(); i++){
        String category = products.get(i).getCategory_code();
        if(!categories.contains(category)){ categories.add(category); }
    }
}catch(Exception e){
    response.setStatus(503);
    products.clear();
    categories.clear();
    pageMessage = "상품 정보를 불러오지 못했습니다. 잠시 후 다시 이용해 주세요.";
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>TechOn - 대여 신청</title>
<link rel="stylesheet" href="<%=ctx%>/rental/rental.css?v=20261207-2">
<script src="<%=ctx%>/rental/rental.js?v=20261207-2" defer></script>
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>
<div class="rental-container">
    <div class="sub-tab"><a class="on" href="<%=ctx%>/rental/rental_main.jsp">대여 신청</a><a href="<%=ctx%>/rental/list.jsp">내 대여 내역</a></div>
    <h1>대여 신청</h1>
    <p class="page-desc">필요한 제품과 대여 기간을 선택해 주세요.</p>
    <% if(pageMessage != null){ %><p class="form-message" role="alert"><%=rdao.changeHtml(pageMessage)%></p><% } %>
    <form name="rentalForm" method="post" action="<%=ctx%>/rental/list.jsp" accept-charset="UTF-8" onsubmit="return rentalCheck()">
        <input type="hidden" name="csrf" value="<%=rdao.changeHtml(csrfToken)%>">
        <input type="hidden" name="action" value="apply">
        <input type="hidden" name="expected_cost" value="0">
        <div class="rental-card">
            <h2>신청자 정보</h2>
            <p class="section-desc">회원정보를 기준으로 신청됩니다.</p>
            <table class="form-table applicant-table">
                <tr><th><label for="rentalName">이름</label></th><td><input id="rentalName" type="text" maxlength="30" readonly value="<%=rdao.changeHtml(currentMember.getName())%>"></td>
                    <th><label for="rentalPhone">연락처</label></th><td><input id="rentalPhone" type="text" maxlength="20" readonly value="<%=rdao.changeHtml(currentMember.getPhone())%>"></td></tr>
                <tr><th><label for="rentalEmail">이메일</label></th><td colspan="3"><input id="rentalEmail" type="text" maxlength="50" readonly value="<%=rdao.changeHtml(currentMember.getEmail())%>"></td></tr>
                <tr><th><label for="rentalAddress">주소</label></th><td colspan="3"><input id="rentalAddress" type="text" maxlength="200" readonly value="<%=rdao.changeHtml(currentMember.getAddress())%>"></td></tr>
            </table>
        </div>
        <div class="rental-card rental-choice-card">
            <h2>대여 정보</h2>
            <table class="product-layout"><tr>
                <td class="selection-column">
                    <label class="field-label" for="categorySelect">제품 분류</label>
                    <select id="categorySelect" onchange="changeCategory()">
                        <option value="">제품 분류를 선택하세요</option>
                        <% for(int i=0; i<categories.size(); i++){ String code=categories.get(i); %>
                        <option value="<%=rdao.changeHtml(code)%>"><%=rdao.changeHtml(rdao.getCategoryName(code))%></option>
                        <% } %>
                    </select>
                    <label class="field-label" for="productSelect">제품 모델</label>
                    <select id="productSelect" name="rental_prod_num" onchange="changeProduct()" disabled>
                        <option value="">제품 분류를 먼저 선택하세요</option>
                    </select>
                    <label class="field-label" for="startDate">시작일</label>
                    <input id="startDate" type="date" name="start_date" onchange="calculateCost(false)">
                    <label class="field-label" for="endDate">종료일</label>
                    <input id="endDate" type="date" name="end_date" onchange="calculateCost(false)">
                    <p class="field-help">시작일과 종료일을 모두 포함해 계산합니다.</p>
                    <% if(products.size()==0){ %><p class="field-help">등록된 대여 제품이 없습니다.</p><% } %>
                </td>
                <td class="preview-column">
                    <div class="product-summary">
                        <div id="emptyProduct" class="product-empty">제품을 선택하면 사진과 요금이 표시됩니다.</div>
                        <% for(int i=0; i<products.size(); i++){ RentalBean p=products.get(i); String image=rdao.changeHtml(rdao.getImagePath(ctx,application.getRealPath("/images/rental"),p.getRental_prod_num())); %>
                        <div class="product-preview" id="product_<%=p.getRental_prod_num()%>" style="display:none;">
                            <div class="product-image-box">
                                <% if(!image.equals("")){ %>
                                <img src="<%=image%>" alt="<%=rdao.changeHtml(p.getModel_name())%>" onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                                <span class="image-empty-label" style="display:none;">제품 사진이 없습니다.</span>
                                <% }else{ %><span class="image-empty-label">제품 사진이 없습니다.</span><% } %>
                            </div>
                            <h3><%=rdao.changeHtml(p.getModel_name())%></h3>
                            <div class="rate-guide">기본 <%=df.format(p.getDay_price())%>원/일
                            </div>
                        </div>
                        <% } %>
                        <table class="price-table">
                            <tr><td>대여 기간</td><td><input type="text" name="rental_days" value="0일" readonly aria-label="대여 기간"></td></tr>
                            <tr><td>적용 일일 대여료</td><td><input type="text" name="daily_price" value="0원" readonly aria-label="적용 일일 대여료"></td></tr>
                        </table>
                        <div class="total-area"><span>총 대여 비용</span><input type="text" name="total_price" value="0원" readonly aria-label="총 대여 비용"></div>
                    </div>
                </td>
            </tr></table>
            <label class="field-label method-title">대여 방법</label>
            <div class="method-row">
                <label class="choice"><input type="radio" name="rental_method" value="방문" checked> 방문</label>
                <label class="choice"><input type="radio" name="rental_method" value="출장"> 출장</label>
                <label class="choice"><input type="radio" name="rental_method" value="배송"> 배송</label>
            </div>
            <label class="field-label" for="rentalNote">요청사항</label>
            <textarea id="rentalNote" name="rental_note" rows="4" maxlength="160" placeholder="필요한 요청사항을 적어 주세요. (선택)"></textarea>
            <div class="button-row">
                <input type="submit" class="rental-btn" value="대여 신청하기" <% if(products.size()==0){ %>disabled<% } %>>
            </div>
        </div>
    </form>
    <select id="allProducts" style="display:none;" disabled aria-hidden="true">
        <% for(int i=0;i<products.size();i++){ RentalBean p=products.get(i); %>
        <option value="<%=p.getRental_prod_num()%>" data-category="<%=rdao.changeHtml(p.getCategory_code())%>" data-price="<%=p.getDay_price()%>"><%=rdao.changeHtml(p.getModel_name())%></option>
        <% } %>
    </select>
</div>
<%@ include file="/common/footer.jsp" %>
</body>
</html>
