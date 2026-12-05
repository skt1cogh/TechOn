<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@page import="rental.RentalBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.DecimalFormat"%>

<%!

    public int rentalDateNumber(String date){

        if(date == null || date.length() != 10){
            return -1;
        }

        if(date.charAt(4) != '-' || date.charAt(7) != '-'){
            return -1;
        }

        for(int i = 0; i < date.length(); i++){

            if(i != 4 && i != 7){

                if(date.charAt(i) < '0' || date.charAt(i) > '9'){
                    return -1;
                }

            }

        }

        int year = Integer.parseInt(date.substring(0, 4));
        int month = Integer.parseInt(date.substring(5, 7));
        int day = Integer.parseInt(date.substring(8, 10));

        int[] monthDays = {
            31, 28, 31, 30, 31, 30,
            31, 31, 30, 31, 30, 31
        };

        if(year < 1 || month < 1 || month > 12){
            return -1;
        }

        if(year % 400 == 0 ||
            (year % 4 == 0 && year % 100 != 0)){

            monthDays[1] = 29;

        }

        if(day < 1 || day > monthDays[month-1]){
            return -1;
        }

        int y = year - 1;

        int total = y * 365 + y / 4 - y / 100 + y / 400;

        for(int i = 0; i < month-1; i++){
            total = total + monthDays[i];
        }

        total = total + day;

        return total;

    }

%>

<%

    request.setCharacterEncoding("UTF-8");

    ArrayList<RentalBean> lists =
        (ArrayList<RentalBean>)session.getAttribute("rentalPreviewList");

    if(lists == null){

        lists = new ArrayList<RentalBean>();

        session.setAttribute("rentalPreviewList", lists);

    }

    if("POST".equals(request.getMethod())){

        String[] models = {"노트북", "데스크톱", "모니터"};

        int[] prices = {15000, 10000, 4000};

        String rental_name = request.getParameter("rental_name");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");

        String start_date = request.getParameter("start_date");
        String end_date = request.getParameter("end_date");
        String rental_method = request.getParameter("rental_method");
        String rental_note = request.getParameter("rental_note");

        if(rental_name == null || rental_name.trim().equals("")
            || phone == null || phone.trim().equals("")
            || email == null || email.trim().equals("")
            || address == null || address.trim().equals("")){

            out.print("신청자 정보를 입력하세요.");
            return;

        }

        if(!"방문".equals(rental_method)
            && !"출장".equals(rental_method)
            && !"배송".equals(rental_method)){

            out.print("대여 방법을 선택하세요.");
            return;

        }

        if(rental_note == null){
            rental_note = "";
        }

        if(rental_note.length() > 160){

            out.print("요청사항은 최대 160자까지 입력할 수 있습니다.");
            return;

        }

        try{

            int model_index =
                Integer.parseInt(request.getParameter("model_index"));

            if(model_index < 0 || model_index >= models.length){

                out.print("대여 모델을 선택하세요.");
                return;

            }

            int start = rentalDateNumber(start_date);
            int end = rentalDateNumber(end_date);

            if(start == -1 || end == -1 || end < start){

                out.print("대여 기간을 확인하세요.");
                return;

            }

            int days = end - start + 1;

            if(days > 2147483647 / prices[model_index]){

                out.print("대여 기간이 너무 깁니다.");
                return;

            }

            int rental_cost = prices[model_index] * days;

            RentalBean rb = new RentalBean();

            rb.setRental_num(lists.size() + 1);

            rb.setName(rental_name);
            rb.setPhone(phone);
            rb.setEmail(email);
            rb.setAddress(address);

            rb.setModel_name(models[model_index]);
            rb.setStart_date(start_date);
            rb.setEnd_date(end_date);
            rb.setRental_method(rental_method);
            rb.setRental_note(rental_note);
            rb.setRental_cost(rental_cost);
            rb.setRental_status("신청완료");

            lists.add(rb);

            session.setAttribute("rentalPreviewList", lists);

            response.sendRedirect("list.jsp");
            return;

        }catch(Exception e){

            e.printStackTrace();

            out.print("대여 신청 정보를 확인하세요.");
            return;

        }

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

                for(int i = lists.size()-1; i >= 0; i--){

                    RentalBean rb = lists.get(i);

                    String statusClass = "waiting";

                    if(rb.getRental_status().equals("대여중")){

                        statusClass = "renting";

                    }else if(rb.getRental_status().equals("반납완료")){

                        statusClass = "completed";

                    }

            %>

                <tr>

                    <td><%=rb.getRental_num()%></td>

                    <td><%=rb.getModel_name()%></td>

                    <td>
                        <%=rb.getStart_date()%><br>
                        ~ <%=rb.getEnd_date()%>
                    </td>

                    <td><%=rb.getRental_method()%></td>

                    <td>
                        <%=df.format(rb.getRental_cost())%>원
                    </td>

                    <td>

                        <span class="rental-status <%=statusClass%>">

                            <%=rb.getRental_status()%>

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