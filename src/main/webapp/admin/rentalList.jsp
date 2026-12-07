<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="rental.RentalBean,rental.RentalDao,java.util.ArrayList,java.text.DecimalFormat,java.io.File,com.oreilly.servlet.MultipartRequest,com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control","no-store");
response.setHeader("X-Frame-Options","DENY");
String ctx = request.getContextPath();
Object sessionNumber = session.getAttribute("mem_num");
Object sessionId = session.getAttribute("mem_id");
if(!(sessionNumber instanceof Integer) || !(sessionId instanceof String)){
    response.setStatus(403);
    out.print("접근할 수 없습니다.");
    return;
}
int adminNum = ((Integer)sessionNumber).intValue();
String adminId = (String)sessionId;
RentalDao rdao = null;
try{
    rdao = RentalDao.getInstance();
    if(!rdao.isAdmin(adminNum,adminId)){
        response.setStatus(403);
        out.print("접근할 수 없습니다.");
        return;
    }
}catch(Exception e){
    response.setStatus(503);
    out.print("대여 관리 서비스를 이용할 수 없습니다.");
    return;
}
String csrf = (String)session.getAttribute("rentalAdminCsrf");
if(csrf==null){
    csrf = java.util.UUID.randomUUID().toString();
    session.setAttribute("rentalAdminCsrf",csrf);
}
String[] states = {"", "신청완료", "대여중", "반납완료", "취소"};
if("POST".equals(request.getMethod())){
    String message = "요청을 처리하지 못했습니다. 입력 내용을 확인해 주세요.";
    String target = ctx + "/admin/rentalList.jsp";
    String contentType = request.getContentType();
    if(contentType!=null && contentType.toLowerCase(java.util.Locale.ROOT).startsWith("multipart/form-data")){
        File tempDir = null;
        int savedNum=0;
        int productNum = 0;
        target = ctx + "/admin/rentalList.jsp?tab=products";
        try{
            String uploadDir = application.getRealPath("/images/rental");
            String privateDir = application.getRealPath("/WEB-INF");
            if(uploadDir==null || privateDir==null){ throw new java.io.IOException(); }
            File imageDir = new File(uploadDir);
            if(!imageDir.isDirectory() && !imageDir.mkdirs() && !imageDir.isDirectory()){
                throw new java.io.IOException();
            }
            tempDir = new File(privateDir,"rental-upload-"+java.util.UUID.randomUUID().toString());
            if(!tempDir.mkdir()){ throw new java.io.IOException(); }
            MultipartRequest mr = new MultipartRequest(request,tempDir.getAbsolutePath(),6*1024*1024,"UTF-8",new DefaultFileRenamePolicy());
            if(!csrf.equals(mr.getParameter("csrf"))){
                response.setStatus(403);
                out.print("화면을 다시 열어 주세요.");
                return;
            }
            if(!"product".equals(mr.getParameter("action"))){
                response.setStatus(400);
                return;
            }
            productNum = rdao.parseNumber(mr.getParameter("productNum"),0);
            if(productNum>=0){ target += "&product="+productNum; }
            RentalBean product = new RentalBean();
            product.setRental_prod_num(productNum);
            product.setCategory_code(mr.getParameter("category"));
            product.setModel_name(mr.getParameter("model"));
            product.setDay_price(rdao.parseNumber(mr.getParameter("basePrice"),1));
            boolean valid=true;
            String fileName=mr.getFilesystemName("productImageFile");
            File file=mr.getFile("productImageFile");
            String extension="";
            if(fileName!=null || file!=null){
                if(fileName==null || file==null
                    || !file.getCanonicalFile().getParentFile().equals(tempDir.getCanonicalFile())){
                    valid=false;
                }else{
                    extension=rdao.getImageExtension(file,fileName);
                    if(extension.equals("")){ valid=false; }
                }
            }
            if(valid){
                savedNum=rdao.saveProduct(product,adminNum,adminId);
                if(savedNum>0){
                    target=ctx + "/admin/rentalList.jsp?tab=products&product="+savedNum;
                    if(file!=null){
                        rdao.saveProductPhoto(file,uploadDir,savedNum,extension,adminNum,adminId);
                    }
                    message="상품 정보가 저장되었습니다.";
                }
            }
        }catch(Exception e){
            if(savedNum>0){
                message="상품 정보는 저장되었으나 사진을 저장하지 못했습니다. 사진을 다시 등록해 주세요.";
            }else{
                message="상품 정보를 저장하지 못했습니다. 입력 내용과 사진 파일을 확인해 주세요.";
            }
        }finally{
            if(tempDir!=null){
                File[] files=tempDir.listFiles();
                if(files!=null){
                    for(int i=0;i<files.length;i++){ files[i].delete(); }
                }
                tempDir.delete();
            }
        }
    }else{
        if(!csrf.equals(request.getParameter("csrf"))){
            response.setStatus(403);
            out.print("화면을 다시 열어 주세요.");
            return;
        }
        if(!"status".equals(request.getParameter("action"))){
            response.setStatus(400);
            return;
        }
        int rentalNum=rdao.parseNumber(request.getParameter("rentalNum"),1);
        int filter=rdao.parseNumber(request.getParameter("filter"),0);
        if(filter<0 || filter>=states.length){ filter=0; }
        String before=request.getParameter("before");
        String after=request.getParameter("after");
        try{
            if(rdao.updateRentalStatus(rentalNum,before,after,adminNum,adminId)==1){
                message="대여 상태가 변경되었습니다.";
                if(filter!=0){
                    for(int i=1;i<states.length;i++){
                        if(states[i].equals(after)){ filter=i; break; }
                    }
                }
            }else{
                message="현재 대여 상태를 확인한 뒤 다시 요청해 주세요.";
            }
        }catch(Exception e){
            message="대여 상태를 변경하지 못했습니다.";
        }
        target=ctx + "/admin/rentalList.jsp?filter="+filter+"&selected="+rentalNum;
    }
    session.setAttribute("rentalAdminMessage",message);
    response.sendRedirect(target);
    return;
}
String pageMessage=(String)session.getAttribute("rentalAdminMessage");
session.removeAttribute("rentalAdminMessage");
ArrayList<RentalBean> orders=new ArrayList<RentalBean>();
ArrayList<RentalBean> products=new ArrayList<RentalBean>();
try{
    orders=rdao.getAdminRentalList(adminNum,adminId);
    products=rdao.getRentalProductList();
}catch(Exception e){
    response.setStatus(503);
    out.print("대여 관리 정보를 불러오지 못했습니다.");
    return;
}
int initialFilter=rdao.parseNumber(request.getParameter("filter"),0);
if(initialFilter<0 || initialFilter>=states.length){ initialFilter=0; }
int initialOrder=rdao.parseNumber(request.getParameter("selected"),1);
int initialProduct=rdao.parseNumber(request.getParameter("product"),0);
boolean productTab="products".equals(request.getParameter("tab"));

DecimalFormat df = new DecimalFormat("#,##0");
int waitingCount = 0;
int rentingCount = 0;
int doneCount = 0;
int requestCount = 0;
RentalBean selectedOrder = null;
for(int i=0; i<orders.size(); i++){
    RentalBean rb = orders.get(i);
    String status = rb.getRental_status();
    if("신청완료".equals(status)){
        waitingCount++;
    }else if("대여중".equals(status)){
        rentingCount++;
    }else if("반납완료".equals(status)){
        doneCount++;
    }
    if(initialFilter==0 || states[initialFilter].equals(status)){
        requestCount++;
        if(selectedOrder==null || rb.getRental_num()==initialOrder){
            selectedOrder = rb;
        }
    }
}
RentalBean selectedProduct = new RentalBean();
if(initialProduct!=0 && products.size()>0){
    selectedProduct = products.get(0);
    for(int i=0; i<products.size(); i++){
        RentalBean rb = products.get(i);
        if(rb.getRental_prod_num()==initialProduct){
            selectedProduct = rb;
        }
    }
}
int productNumber = selectedProduct.getRental_prod_num();
String category = selectedProduct.getCategory_code();
if(category==null){
    category="NOTEBOOK";
}else if(category.equals("ETC")){
    category="APPLIANCE";
}
String[] categoryCodes = {"NOTEBOOK", "DESKTOP", "MONITOR", "APPLIANCE"};
String photoDirectory = application.getRealPath("/images/rental");
String photoName = rdao.getImageName(photoDirectory,productNumber);
String photoPath = rdao.getImagePath(ctx,photoDirectory,productNumber);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>TechOn - 대여 관리</title>
<style type="text/css">
body {
    margin: 0;
    background-color: #f8f9fa;
    color: #1a1d20;
    font-family: 'Pretendard', 'Noto Sans KR', '맑은 고딕', sans-serif;
    font-size: 14px;
    line-height: 1.6;
}
.rental-admin-header {
    width: 100%;
    background-color: #18191c;
    color: #ffffff;
    border-collapse: collapse;
}
.rental-admin-header td { padding: 10px 22px; height: 50px; }
.rental-admin-header img { width: 90px; height: 30px; vertical-align: middle; }
.rental-admin-header .admin-title { color: #73b0f8; font-weight: bold; font-size: 15px; }
.rental-admin-header a { color: #e5e7eb; text-decoration: none; font-weight: bold; font-size: 13px; border: 1px solid #6c757d; border-radius: 6px; padding: 6px 16px; }
.rental-container { width: 1100px; max-width: 96%; margin: 0 auto; padding: 32px 0 48px; min-height: 580px; }
.rental-container, .rental-container * { box-sizing: border-box; }
.rental-container h1 { font-size: 27px; margin: 0 0 6px; }
.rental-container h2 { font-size: 18px; margin: 0 0 12px; }
.page-desc { color: #76818d; margin: 0 0 20px; }
.sub-tab { border-bottom: 1px solid #dee2e6; margin-bottom: 26px; }
.sub-tab a { display: inline-block; text-decoration: none; background: none; border: none; border-bottom: 2px solid transparent; padding: 10px 18px; color: #6c757d; font-family: inherit; font-size: 14px; font-weight: bold; cursor: pointer; }
.sub-tab a.on { color: #2582dc; border-bottom-color: #2582dc; }
.form-message { padding: 12px 15px; background: #f0f6fe; border: 1px solid #d4e3f4; border-radius: 6px; color: #496989; margin: 0 0 20px; }
.rental-card { background-color: #ffffff; border: 1px solid #dee2e6; border-radius: 10px; padding: 22px; margin-bottom: 20px; }
.stat-table { width: 100%; border-collapse: separate; border-spacing: 12px 0; table-layout: fixed; margin: 0 0 0 -12px; width: calc(100% + 24px); }
.stat-table td { vertical-align: top; }
.stat-card { padding: 18px 20px; }
.stat-card span { display: block; color: #6c757d; font-size: 13px; }
.stat-card strong { display: block; font-size: 28px; margin-top: 3px; }
.stat-card.primary strong { color: #278ef0; }
.filter-tabs { margin-bottom: 18px; }
.filter-tabs a { display: inline-block; text-decoration: none; background: #ffffff; border: 1px solid #dee2e6; border-radius: 6px; padding: 7px 14px; margin-right: 5px; color: #58616c; cursor: pointer; font-family: inherit; font-weight: bold; }
.filter-tabs a.on { border-color: #278ef0; color: #278ef0; background-color: #f0f6fe; }
.admin-layout { width: 100%; border-collapse: collapse; table-layout: fixed; }
.admin-layout > tbody > tr > td { vertical-align: top; }
.admin-list-column { width: 59%; padding-right: 20px; }
.admin-detail-column { width: 41%; }
.section-desc { color: #89929c; font-size: 13px; margin: 0 0 15px; }
.rental-list-table { width: 100%; border-collapse: collapse; }
.rental-list-table th { padding: 11px 6px; border-bottom: 2px solid #343a40; font-size: 13px; color: #343a40; white-space: nowrap; text-align: center; }
.rental-list-table td { padding: 15px 6px; text-align: center; border-bottom: 1px solid #dee2e6; font-size: 13px; vertical-align: middle; }
.rental-list-table td.text-left { text-align: left; }
.rental-list-table tr.selected-row td { background-color: #f0f6fe; }
.rental-list-table tr.clickable-row { cursor: pointer; }
.rental-list-table tr:hover td { background-color: #f8f9fa; }
.rental-list-table tr.selected-row:hover td { background-color: #f0f6fe; }
.model-link { text-decoration: none; background: none; border: 0; color: #2582dc; padding: 0; font: inherit; font-weight: bold; cursor: pointer; text-align: left; }
.small-muted { color: #89929c; font-size: 12px; }
.rental-status { display: inline-block; padding: 4px 9px; border-radius: 20px; font-size: 12px; font-weight: bold; white-space: nowrap; }
.waiting { background-color: #e9f6fe; color: #278ef0; }
.renting { background-color: #fff5dc; color: #99670d; }
.completed { background-color: #edf0f3; color: #626d7a; }
.detail-model { font-size: 21px; font-weight: bold; margin: 0 0 12px; }
.detail-table { width: 100%; border-collapse: collapse; }
.detail-table th { width: 90px; text-align: left; padding: 7px 10px 7px 0; color: #58616c; font-size: 13px; vertical-align: top; }
.detail-table td { padding: 7px 0; text-align: left; overflow-wrap: anywhere; }
.detail-note { padding: 12px; background: #f8f9fa; border-radius: 6px; margin: 14px 0; }
.detail-note p { margin: 4px 0 0; color: #58616c; white-space: pre-wrap; overflow-wrap: anywhere; }
.detail-total { border-top: 1px solid #dee2e6; padding-top: 15px; text-align: right; }
.detail-total span { display: block; color: #58616c; font-size: 13px; }
.detail-total strong { display: block; font-size: 27px; color: #278ef0; }
.button-row { text-align: right; margin-top: 18px; }
.rental-btn, .btn-outline { text-decoration: none; display: inline-block; font-family: inherit; font-size: 14px; font-weight: bold; border-radius: 6px; padding: 10px 18px; cursor: pointer; }
.rental-btn { background-color: #278ef0; color: white; border: 1px solid #278ef0; }
.rental-btn:hover { background-color: #147bd8; }
.btn-outline { background: white; color: #58616c; border: 1px solid #d4dbe3; }
.btn-outline:hover { color: #278ef0; border-color: #278ef0; }
.product-form label { display: block; font-size: 13px; color: #58616c; font-weight: bold; margin: 12px 0 4px; }
.product-form input, .product-form select { width: 100%; padding: 10px; border: 1px solid #d4dbe3; border-radius: 5px; font: inherit; background-color: #ffffff; }
.photo-area { background-color: #f8f9fa; border: 1px solid #dee2e6; border-radius: 6px; text-align: center; padding: 12px; margin-bottom: 8px; }
.photo-area img { display: none; max-width: 100%; max-height: 180px; margin: 0 auto; }
.photo-area p { color: #89929c; padding: 24px 0; margin: 0; font-size: 13px; }
.photo-name { color: #58616c; font-size: 12px; margin: 5px 0 0; overflow-wrap: anywhere; }
.product-form input[type=file] { font-size: 13px; }
.product-form input[type=file]::file-selector-button { background-color: #ffffff; color: #58616c; border: 1px solid #d4dbe3; border-radius: 5px; padding: 7px 12px; margin-right: 10px; font: inherit; font-weight: bold; cursor: pointer; }
.product-form input[type=file]::file-selector-button:hover { color: #278ef0; border-color: #278ef0; }
.rate-table { width: 100%; table-layout: fixed; border-collapse: collapse; }
.rate-table td, .rate-table th { padding: 5px 4px; text-align: left; }
.rate-table th { color: #58616c; font-size: 12px; }
.muted { color: #7c8793; font-size: 13px; }
@media(max-width: 760px) {
    .admin-layout, .admin-layout > tbody, .admin-layout > tbody > tr, .admin-layout > tbody > tr > td { display: block; width: 100%; }
    .admin-list-column { padding-right: 0; }
    .stat-card { padding: 10px; }
    .stat-card strong { font-size: 20px; }
}
</style>
</head>
<body>
<table class="rental-admin-header" cellspacing="0">
<tr>
    <td width="25%"><img src="<%=ctx%>/images/techon_white.png" alt="TechOn"></td>
    <td width="50%" align="center" class="admin-title">대여 관리</td>
    <td width="25%" align="right"></td>
</tr>
</table>
<div class="rental-container">
    <div class="sub-tab">
        <a href="<%=ctx%>/admin/rentalList.jsp" class="<%=productTab ? "" : "on"%>">대여 신청 관리</a>
        <a href="<%=ctx%>/admin/rentalList.jsp?tab=products" class="<%=productTab ? "on" : ""%>">대여 상품 · 요금 관리</a>
    </div>
    <% if(pageMessage!=null){ %>
    <p class="form-message"><%=rdao.changeHtml(pageMessage)%></p>
    <% } %>
    <% if(!productTab){ %>
    <h1>대여 관리</h1>
    <p class="page-desc">신청 내역을 확인하고 대여 승인과 반납을 처리하세요.</p>
    <table class="stat-table">
        <tr>
            <td><div class="rental-card stat-card primary"><span>전체 신청</span><strong><%=orders.size()%>건</strong></div></td>
            <td><div class="rental-card stat-card"><span>신청완료</span><strong><%=waitingCount%>건</strong></div></td>
            <td><div class="rental-card stat-card"><span>대여중</span><strong><%=rentingCount%>건</strong></div></td>
            <td><div class="rental-card stat-card"><span>반납완료</span><strong><%=doneCount%>건</strong></div></td>
        </tr>
    </table>
    <div class="filter-tabs">
        <% for(int i=0; i<states.length; i++){ %>
        <a href="<%=ctx%>/admin/rentalList.jsp?filter=<%=i%>" class="<%=i==initialFilter ? "on" : ""%>"><%=i==0 ? "전체" : states[i]%></a>
        <% } %>
    </div>
    <table class="admin-layout">
        <tr>
            <td class="admin-list-column">
                <div class="rental-card">
                    <h2>대여 신청 내역</h2>
                    <p class="section-desc">총 <%=requestCount%>건 · 신청 내역을 누르면 상세정보를 확인할 수 있습니다.</p>
                    <table class="rental-list-table">
                        <tr><th>번호</th><th>신청자 · 모델명</th><th>대여 기간</th><th>상태</th></tr>
                        <% if(requestCount==0){ %>
                        <tr><td colspan="4">대여 신청 내역이 없습니다.</td></tr>
                        <% } %>
                        <% for(int i=0; i<orders.size(); i++){
                            RentalBean rb = orders.get(i);
                            String status = rb.getRental_status();
                            if(initialFilter!=0 && !states[initialFilter].equals(status)){
                                continue;
                            }
                            String rowClass = "clickable-row";
                            if(selectedOrder!=null && selectedOrder.getRental_num()==rb.getRental_num()){
                                rowClass += " selected-row";
                            }
                            String statusClass = "completed";
                            if("신청완료".equals(status)){
                                statusClass = "waiting";
                            }else if("대여중".equals(status)){
                                statusClass = "renting";
                            }
                            String detailUrl = ctx + "/admin/rentalList.jsp?filter="+initialFilter+"&selected="+rb.getRental_num();
                        %>
                        <tr class="<%=rowClass%>" onclick="location.href='<%=rdao.changeHtml(detailUrl)%>'">
                            <td><%=rb.getRental_num()%></td>
                            <td class="text-left"><span class="small-muted"><%=rdao.changeHtml(rb.getName())%></span><br><a class="model-link" href="<%=rdao.changeHtml(detailUrl)%>"><%=rdao.changeHtml(rb.getModel_name())%></a></td>
                            <td><%=rdao.changeHtml(rb.getStart_date())%><br>~ <%=rdao.changeHtml(rb.getEnd_date())%></td>
                            <td><span class="rental-status <%=statusClass%>"><%=rdao.changeHtml(status)%></span></td>
                        </tr>
                        <% } %>
                    </table>
                </div>
            </td>
            <td class="admin-detail-column">
                <div class="rental-card">
                    <h2>신청 상세정보</h2>
                    <% if(selectedOrder==null){ %>
                    <p class="muted">확인할 신청 내역이 없습니다.</p>
                    <% }else{
                        RentalBean rb = selectedOrder;
                        String status = rb.getRental_status();
                    %>
                    <p class="detail-model"><%=rdao.changeHtml(rb.getModel_name())%></p>
                    <table class="detail-table">
                        <tr><th>신청 번호</th><td><%=rb.getRental_num()%></td></tr>
                        <tr><th>회원 이름</th><td><%=rdao.changeHtml(rb.getName())%></td></tr>
                        <tr><th>회원 연락처</th><td><%=rdao.changeHtml(rb.getPhone())%></td></tr>
                        <tr><th>회원 이메일</th><td><%=rdao.changeHtml(rb.getEmail())%></td></tr>
                        <tr><th>회원 주소</th><td><%=rdao.changeHtml(rb.getAddress())%></td></tr>
                        <tr><th>대여 기간</th><td><%=rdao.changeHtml(rb.getStart_date())%> ~ <%=rdao.changeHtml(rb.getEnd_date())%></td></tr>
                        <tr><th>대여 방법</th><td><%=rdao.changeHtml(rb.getRental_method())%></td></tr>
                        <tr><th>진행 상태</th><td><%=rdao.changeHtml(status)%></td></tr>
                    </table>
                    <div class="detail-note"><b>요청사항</b><p><%=rb.getRental_note()==null || rb.getRental_note().equals("") ? "없음" : rdao.changeHtml(rb.getRental_note())%></p></div>
                    <div class="detail-total"><span>총 대여 비용</span><strong><%=df.format(rb.getRental_cost())%>원</strong></div>
                    <form action="<%=ctx%>/admin/rentalList.jsp" method="post" onsubmit="return confirm('대여 상태를 변경하시겠습니까?')">
                        <input type="hidden" name="csrf" value="<%=rdao.changeHtml(csrf)%>">
                        <input type="hidden" name="action" value="status">
                        <input type="hidden" name="rentalNum" value="<%=rb.getRental_num()%>">
                        <input type="hidden" name="before" value="<%=rdao.changeHtml(status)%>">
                        <input type="hidden" name="filter" value="<%=initialFilter%>">
                        <div class="button-row">
                            <% if("신청완료".equals(status)){ %>
                            <button type="submit" class="btn-outline" name="after" value="취소">신청 취소</button>
                            <button type="submit" class="rental-btn" name="after" value="대여중">대여 승인</button>
                            <% }else if("대여중".equals(status)){ %>
                            <button type="submit" class="btn-outline" name="after" value="신청완료">승인 취소</button>
                            <button type="submit" class="rental-btn" name="after" value="반납완료">반납 완료 처리</button>
                            <% }else if("반납완료".equals(status)){ %>
                            <button type="submit" class="btn-outline" name="after" value="대여중">반납 취소</button>
                            <% }else if("취소".equals(status)){ %>
                            <button type="submit" class="btn-outline" name="after" value="신청완료">신청 복구</button>
                            <% } %>
                        </div>
                    </form>
                    <% } %>
                </div>
            </td>
        </tr>
    </table>
    <% }else{ %>
    <h1>대여 상품 관리</h1>
    <p class="page-desc">대여 상품과 일일 요금을 관리하세요.</p>
    <table class="admin-layout">
        <tr>
            <td class="admin-list-column">
                <div class="rental-card">
                    <h2>등록된 대여 상품</h2>
                    <p class="section-desc">총 <%=products.size()%>개 · 상품을 누르면 수정할 수 있습니다.</p>
                    <table class="rental-list-table">
                        <tr><th>번호</th><th>분류</th><th>모델명</th><th>기본 일일 요금</th></tr>
                        <% if(products.size()==0){ %>
                        <tr><td colspan="4">등록된 대여 상품이 없습니다.</td></tr>
                        <% } %>
                        <% for(int i=0; i<products.size(); i++){
                            RentalBean rb = products.get(i);
                            String rowClass = "clickable-row";
                            if(productNumber==rb.getRental_prod_num()){
                                rowClass += " selected-row";
                            }
                            String detailUrl = ctx + "/admin/rentalList.jsp?tab=products&product="+rb.getRental_prod_num();
                        %>
                        <tr class="<%=rowClass%>" onclick="location.href='<%=rdao.changeHtml(detailUrl)%>'">
                            <td><%=rb.getRental_prod_num()%></td>
                            <td><%=rdao.changeHtml(rdao.getCategoryName(rb.getCategory_code()))%></td>
                            <td><a class="model-link" href="<%=rdao.changeHtml(detailUrl)%>"><%=rdao.changeHtml(rb.getModel_name())%></a></td>
                            <td><%=df.format(rb.getDay_price())%>원/일</td>
                        </tr>
                        <% } %>
                    </table>
                    <div class="button-row"><a class="btn-outline" href="<%=ctx%>/admin/rentalList.jsp?tab=products&amp;product=0">새 상품 등록</a></div>
                </div>
            </td>
            <td class="admin-detail-column">
                <div class="rental-card product-form">
                    <h2><%=productNumber==0 ? "새 대여 상품 등록" : "대여 상품 정보"%></h2>
                    <form name="productForm" method="post" action="<%=ctx%>/admin/rentalList.jsp" enctype="multipart/form-data" accept-charset="UTF-8" onsubmit="return productCheck()">
                        <input type="hidden" name="csrf" value="<%=rdao.changeHtml(csrf)%>">
                        <input type="hidden" name="action" value="product">
                        <input type="hidden" name="productNum" value="<%=productNumber%>">
                        <label for="category">제품 분류</label>
                        <select id="category" name="category">
                            <% for(int i=0; i<categoryCodes.length; i++){ %>
                            <option value="<%=categoryCodes[i]%>" <%=categoryCodes[i].equals(category) ? "selected" : ""%>><%=rdao.getCategoryName(categoryCodes[i])%></option>
                            <% } %>
                        </select>
                        <label for="model">제품 모델명</label>
                        <input type="text" id="model" name="model" maxlength="100" value="<%=rdao.changeHtml(selectedProduct.getModel_name())%>">
                        <label for="productImageFile">제품 사진</label>
                        <div class="photo-area">
                            <img id="productImage" alt="제품 사진" data-original="<%=rdao.changeHtml(photoPath)%>" <% if(!photoPath.equals("")){ %>src="<%=rdao.changeHtml(photoPath)%>" style="display:block;"<% } %> onload="this.style.display='block';document.getElementById('emptyPhoto').style.display='none';" onerror="this.style.display='none';document.getElementById('emptyPhoto').style.display='block';">
                            <p id="emptyPhoto" <% if(!photoPath.equals("")){ %>style="display:none;"<% } %>>등록된 사진이 없습니다.</p>
                        </div>
                        <input type="file" id="productImageFile" name="productImageFile" accept="image/jpeg,image/png,image/webp,image/gif" onchange="showPhoto()">
                        <p class="photo-name" id="savedPhotoName"><%=rdao.changeHtml(photoName)%></p>
                        <label for="basePrice">기본 일일 요금 (원)</label>
                        <input type="text" id="basePrice" name="basePrice" inputmode="numeric" maxlength="10" value="<%=productNumber==0 ? "" : String.valueOf(selectedProduct.getDay_price())%>">
                        <div class="button-row"><button type="submit" class="rental-btn">상품 정보 저장</button></div>
                    </form>
                </div>
            </td>
        </tr>
    </table>
    <% } %>
</div>
<%@ include file="/common/footer.jsp" %>
<script type="text/javascript">
function productCheck(){
    var fm = document.productForm;
    if(fm.model.value.trim()==""){
        alert("모델명을 입력하세요.");
        fm.model.focus();
        return false;
    }
    var price = fm.basePrice.value;
    if(price==""){
        alert("기본 일일 요금을 입력하세요.");
        fm.basePrice.focus();
        return false;
    }
    for(var i=0; i<price.length; i++){
        if(price.charAt(i)<"0" || price.charAt(i)>"9"){
            alert("요금은 숫자로 입력하세요.");
            fm.basePrice.focus();
            return false;
        }
    }
    if(parseInt(price,10)<1 || parseInt(price,10)>2147483647){
        alert("기본 일일 요금을 확인하세요.");
        return false;
    }
    return confirm("상품 정보를 저장하시겠습니까?");
}
var previewUrl = "";
function restorePhoto(){
    var img = document.getElementById("productImage");
    var original = img.getAttribute("data-original");
    document.getElementById("savedPhotoName").style.display="block";
    if(original==""){
        img.removeAttribute("src");
        img.style.display="none";
        document.getElementById("emptyPhoto").style.display="block";
    }else{
        img.src=original;
    }
}
function showPhoto(){
    var input = document.productForm.productImageFile;
    var img = document.getElementById("productImage");
    if(previewUrl!=""){
        URL.revokeObjectURL(previewUrl);
        previewUrl="";
    }
    if(input.files.length==0){
        restorePhoto();
        return;
    }
    var file = input.files[0];
    if(file.size==0 || file.size>5*1024*1024 || file.name.length>100){
        alert("사진은 5MB 이하, 파일명은 100자 이내로 선택하세요.");
        input.value="";
        restorePhoto();
        return;
    }
    if(file.type!="image/jpeg" && file.type!="image/png" && file.type!="image/gif" && file.type!="image/webp"){
        alert("JPG, PNG, WEBP, GIF 사진을 선택하세요.");
        input.value="";
        restorePhoto();
        return;
    }
    document.getElementById("savedPhotoName").style.display="none";
    previewUrl=URL.createObjectURL(file);
    img.src=previewUrl;
}
</script>
</body>
</html>
