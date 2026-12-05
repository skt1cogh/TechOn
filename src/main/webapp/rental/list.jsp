<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@page import="rental.RentalBean"%>
<%@page import="rental.RentalDao"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.DecimalFormat"%>

<%
    request.setCharacterEncoding("UTF-8");

    String remote = request.getRemoteAddr();

    if(!"127.0.0.1".equals(remote)
        && !"0:0:0:0:0:0:0:1".equals(remote)
        && !"::1".equals(remote)){

        response.setStatus(403);
        out.print("접근할 수 없습니다.");
        return;
    }

    String mem_id = "rental_test";

    RentalDao rdao = null;
    RentalBean member = null;

    try{

        rdao = RentalDao.getInstance();
        member = rdao.getMember(mem_id);

        if(member == null || !"USER".equals(member.getRole())){

            out.print("회원정보를 확인하세요.");
            return;
        }

    }catch(Exception e){

        out.print("회원정보를 불러오지 못했습니다.");
        return;
    }

    int mem_num = member.getMem_num();

    if("POST".equals(request.getMethod())){

        String rental_name =
            request.getParameter("rental_name");

        String rental_phone =
            request.getParameter("rental_phone");

        String rental_email =
            request.getParameter("rental_email");

        String rental_address =
            request.getParameter("rental_address");

        String start_date =
            request.getParameter("start_date");

        String end_date =
            request.getParameter("end_date");

        String rental_method =
            request.getParameter("rental_method");

        String rental_note =
            request.getParameter("rental_note");

        if(rental_name == null || rental_name.trim().equals("")){

            rental_name = member.getName();
        }

        if(rental_phone == null || rental_phone.trim().equals("")){

            rental_phone = member.getPhone();
        }

        if(rental_email == null || rental_email.trim().equals("")){

            rental_email = member.getEmail();
        }

        if(rental_address == null || rental_address.trim().equals("")){

            rental_address = member.getAddress();
        }

        if(rental_name == null || rental_name.trim().equals("")
            || rental_phone == null || rental_phone.trim().equals("")
            || rental_email == null || rental_email.trim().equals("")
            || rental_address == null || rental_address.trim().equals("")){

            out.print("신청자 정보를 입력하세요.");
            return;
        }

        rental_name = rental_name.trim();
        rental_phone = rental_phone.trim();
        rental_email = rental_email.trim();
        rental_address = rental_address.trim();

        if(rental_name.length() > 30
            || rental_phone.length() > 20
            || rental_email.length() > 50
            || rental_address.length() > 200){

            out.print("신청자 정보의 입력 길이를 확인하세요.");
            return;
        }

        if(rental_note == null){
            rental_note = "";
        }

        if(rental_note.length() > 160){

            out.print("요청사항은 최대 160자까지 입력할 수 있습니다.");
            return;
        }

        if(!"방문".equals(rental_method)
            && !"출장".equals(rental_method)
            && !"배송".equals(rental_method)){

            out.print("대여 방법을 확인하세요.");
            return;
        }

        try{

            int rental_prod_num =
                Integer.parseInt(
                    request.getParameter("rental_prod_num"));

            RentalBean product =
                rdao.getRentalProduct(rental_prod_num);

            if(product == null || product.getDay_price() <= 0){

                out.print("대여 상품을 확인하세요.");
                return;
            }

            int days =
                rdao.getRentalDays(start_date, end_date);

            if(days < 1){

                out.print("대여 기간을 확인하세요.");
                return;
            }

            int day_price = product.getDay_price();

            if(days > 2147483647 / day_price){

                out.print("대여 기간이 너무 깁니다.");
                return;
            }

            int rental_cost = day_price * days;

            RentalBean rb = new RentalBean();

            rb.setMem_num(mem_num);
            rb.setRental_prod_num(rental_prod_num);

            rb.setName(rental_name);
            rb.setPhone(rental_phone);
            rb.setEmail(rental_email);
            rb.setAddress(rental_address);

            rb.setRental_note(rental_note);
            rb.setRental_cost(rental_cost);
            rb.setRental_method(rental_method);
            rb.setStart_date(start_date);
            rb.setEnd_date(end_date);

            int cnt = rdao.insertRental(rb);

            if(cnt == 1){

                response.sendRedirect("list.jsp");
                return;

            }else{

                out.print("대여 신청에 실패했습니다.");
                return;
            }

        }catch(Exception e){

            out.print("대여 신청에 실패했습니다.");
            return;
        }

    }

    ArrayList<RentalBean> lists = null;

    try{

        lists = rdao.getRentalList(mem_num);

    }catch(Exception e){

        out.print("대여 내역을 불러오지 못했습니다.");
        return;
    }

    DecimalFormat df = new DecimalFormat("###,###");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>TechOn - 내 대여 내역</title>

<link rel="stylesheet" type="text/css"
    href="<%=request.getContextPath()%>/rental/rental.css">

</head>

<body>

<%@ include file="/common/header.jsp" %>

<div class="rental-container">

    <div class="sub-tab">

        <a href="rental_main.jsp">대여 신청</a>
        <a href="list.jsp" class="on">내 대여 내역</a>
        <span>대여 관리</span>

    </div>

    <h1>내 대여 내역</h1>

    <p class="page-desc">
        신청한 대여의 진행 상태를 확인하세요.
    </p>

    <div class="rental-card">

        <p class="list-count">
            총 <b><%=lists.size()%></b>건
        </p>

        <table class="rental-list-table">

            <tr>

                <th>번호</th>
                <th>모델명</th>
                <th>대여 기간</th>
                <th>방법</th>
                <th>총비용</th>
                <th>상태</th>

            </tr>

            <% if(lists.size() == 0){ %>

                <tr>

                    <td colspan="6">
                        신청한 대여 내역이 없습니다.
                    </td>

                </tr>

            <% }else{

                for(int i = 0; i < lists.size(); i++){

                    RentalBean rb = lists.get(i);

                    String statusClass = "waiting";

                    if("대여중".equals(rb.getRental_status())){

                        statusClass = "renting";

                    }else if("반납완료".equals(rb.getRental_status())
                        || "취소".equals(rb.getRental_status())){

                        statusClass = "completed";
                    }
            %>

                <tr>

                    <td>
                        <%=rb.getRental_num()%>
                    </td>

                    <td>
                        <%=rdao.changeHtml(rb.getModel_name())%>
                    </td>

                    <td>
                        <%=rb.getStart_date()%><br>
                        ~ <%=rb.getEnd_date()%>
                    </td>

                    <td>
                        <%=rdao.changeHtml(rb.getRental_method())%>
                    </td>

                    <td>
                        <%=df.format(rb.getRental_cost())%>원
                    </td>

                    <td>

                        <span class="rental-status <%=statusClass%>">

                            <%=rdao.changeHtml(rb.getRental_status())%>

                        </span>

                    </td>

                </tr>

            <%
                }
            }
            %>

        </table>

    </div>

    <div class="button-row">

        <input type="button"
            class="rental-btn"
            value="대여 신청하기"
            onclick="location.href='rental_main.jsp'">

    </div>

</div>

<%@ include file="/common/footer.jsp" %>

</body>
</html>