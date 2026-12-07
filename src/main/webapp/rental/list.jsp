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
if("POST".equals(request.getMethod())){
    String action=request.getParameter("action");
    String resultMessage="요청을 처리하지 못했습니다. 입력 내용을 확인해 주세요.";
    String nextPage=ctx + "/rental/list.jsp";
    try{
        if("apply".equals(action)){
            nextPage=ctx + "/rental/rental_main.jsp";
            RentalBean rb=new RentalBean();
            rb.setMem_num(currentMember.getMem_num());
            rb.setRental_prod_num(Integer.parseInt(request.getParameter("rental_prod_num")));
            rb.setStart_date(request.getParameter("start_date"));
            rb.setEnd_date(request.getParameter("end_date"));
            rb.setRental_method(request.getParameter("rental_method"));
            rb.setRental_note(request.getParameter("rental_note"));
            int expected=Integer.parseInt(request.getParameter("expected_cost"));
            int cnt=rdao.insertRental(rb,currentMember.getMem_id(),expected);
            if(cnt==1){ resultMessage="대여 신청이 완료되었습니다."; nextPage=ctx + "/rental/list.jsp"; }
            else if(cnt==-2){ resultMessage="상품 요금이 변경되었습니다. 금액을 다시 확인하고 신청해 주세요."; }
        }else if("cancel".equals(action)){
            int number=Integer.parseInt(request.getParameter("rental_num"));
            int cnt=rdao.cancelRental(number,currentMember.getMem_num(),currentMember.getMem_id());
            if(cnt==1){ resultMessage="대여 신청이 취소되었습니다."; }
            else{ resultMessage="신청완료 상태인 본인 내역만 취소할 수 있습니다."; }
        }
    }catch(Exception e){
        resultMessage="요청을 처리하지 못했습니다. 입력 내용을 확인하고 다시 이용해 주세요.";
    }
    session.setAttribute("rentalMessage",resultMessage);
    response.sendRedirect(nextPage);
    return;
}
String pageMessage=(String)session.getAttribute("rentalMessage");
session.removeAttribute("rentalMessage");
ArrayList<RentalBean> lists=new ArrayList<RentalBean>();
try{ lists=rdao.getRentalList(currentMember.getMem_num(),currentMember.getMem_id()); }
catch(Exception e){ response.setStatus(503);pageMessage="대여 내역을 불러오지 못했습니다. 잠시 후 다시 이용해 주세요."; }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>TechOn - 내 대여 내역</title>
<link rel="stylesheet" href="<%=ctx%>/rental/rental.css?v=20261207-2">
</head>
<body class="rental-page">
<%@ include file="/common/header.jsp" %>
<div class="rental-container">
    <div class="sub-tab"><a href="<%=ctx%>/rental/rental_main.jsp">대여 신청</a><a href="<%=ctx%>/rental/list.jsp" class="on">내 대여 내역</a></div>
    <h1>내 대여 내역</h1><p class="page-desc">신청한 대여의 진행 상태를 확인하세요.</p>
    <% if(pageMessage!=null){ %><p class="form-message" role="status"><%=rdao.changeHtml(pageMessage)%></p><% } %>
    <div class="rental-card">
        <p class="list-count">총 <b><%=lists.size()%></b>건</p>
        <table class="rental-list-table">
            <tr><th>번호</th><th>모델명</th><th>대여 기간</th><th>방법</th><th>총비용</th><th>상태</th><th>신청 취소</th></tr>
            <% if(lists.size()==0){ %><tr><td colspan="7" class="empty-row">신청한 대여 내역이 없습니다.</td></tr><% } %>
            <% for(int i=0;i<lists.size();i++){ RentalBean rb=lists.get(i); String state="waiting";
                if("대여중".equals(rb.getRental_status())){state="renting";}
                else if(!"신청완료".equals(rb.getRental_status())){state="completed";} %>
            <tr>
                <td><%=rb.getRental_num()%></td><td><%=rdao.changeHtml(rb.getModel_name())%></td>
                <td><%=rdao.changeHtml(rb.getStart_date())%><br>~ <%=rdao.changeHtml(rb.getEnd_date())%></td>
                <td><%=rdao.changeHtml(rb.getRental_method())%></td><td><%=df.format(rb.getRental_cost())%>원</td>
                <td><span class="rental-status <%=state%>"><%=rdao.changeHtml(rb.getRental_status())%></span></td>
                <td><% if("신청완료".equals(rb.getRental_status())){ %>
                    <form action="<%=ctx%>/rental/list.jsp" method="post" onsubmit="return confirm('대여 신청을 취소하시겠습니까?')">
                        <input type="hidden" name="csrf" value="<%=rdao.changeHtml(csrfToken)%>">
                        <input type="hidden" name="action" value="cancel"><input type="hidden" name="rental_num" value="<%=rb.getRental_num()%>">
                        <input type="submit" value="취소" class="btn-small">
                    </form>
                <% }else{ %>—<% } %></td>
            </tr>
            <% } %>
        </table>
    </div>
    <div class="button-row"><a class="rental-btn" href="<%=ctx%>/rental/rental_main.jsp">대여 신청하기</a></div>
</div>
<%@ include file="/common/footer.jsp" %>
</body>
</html>
