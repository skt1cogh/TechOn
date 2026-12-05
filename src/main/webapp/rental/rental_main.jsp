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

    ArrayList<RentalBean> products = null;

    try{

        rdao = RentalDao.getInstance();
        member = rdao.getMember(mem_id);

        if(member == null || !"USER".equals(member.getRole())){

            out.print("회원정보를 확인하세요.");
            return;
        }

        products = rdao.getRentalProductList();

    }catch(Exception e){

        out.print("대여 서비스를 이용할 수 없습니다.");
        return;
    }

    DecimalFormat df = new DecimalFormat("###,###");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>TechOn - 대여 신청</title>

<link rel="stylesheet" type="text/css"
    href="<%=request.getContextPath()%>/rental/rental.css">

<script type="text/javascript">

function clearCost(){

    document.rentalForm.daily_price.value = "0원";
    document.rentalForm.rental_days.value = "0일";
    document.rentalForm.total_price.value = "0원";

}

function priceText(price){

    var str = price + "";
    var result = "";

    for(var i = 0; i < str.length; i++){

        if(i != 0 && (str.length-i) % 3 == 0){
            result = result + ",";
        }

        result = result + str.substring(i, i+1);
    }

    return result;

}

function calculateCost(){

    var prices = new Array();

    <%
        for(int i = 0; i < products.size(); i++){

            RentalBean rb = products.get(i);
    %>

        prices[<%=rb.getRental_prod_num()%>] =
            <%=rb.getDay_price()%>;

    <%
        }
    %>

    var productNum =
        document.rentalForm.rental_prod_num.value;

    var start = document.rentalForm.start_date.value;
    var end = document.rentalForm.end_date.value;

    clearCost();

    if(productNum == ""){

        alert("대여할 모델을 선택하세요.");
        document.rentalForm.rental_prod_num.focus();
        return false;
    }

    if(start == ""){

        alert("대여 시작일을 선택하세요.");
        document.rentalForm.start_date.focus();
        return false;
    }

    if(end == ""){

        alert("대여 종료일을 선택하세요.");
        document.rentalForm.end_date.focus();
        return false;
    }

    if(start.length != 10 || end.length != 10){

        alert("대여 기간을 확인하세요.");
        return false;
    }

    var startDate = new Date(start);
    var endDate = new Date(end);

    if(isNaN(endDate-startDate)){

        alert("대여 기간을 확인하세요.");
        return false;
    }

    if(endDate < startDate){

        alert("종료일은 시작일보다 빠를 수 없습니다.");
        document.rentalForm.end_date.focus();
        return false;
    }

    var days =
        (endDate-startDate) / (1000*60*60*24) + 1;

    var dailyPrice = prices[parseInt(productNum)];

    if(isNaN(dailyPrice) || dailyPrice <= 0){

        alert("대여 상품을 확인하세요.");
        return false;
    }

    var totalPrice = dailyPrice * days;

    if(totalPrice > 2147483647){

        alert("대여 기간이 너무 깁니다.");
        return false;
    }

    document.rentalForm.daily_price.value =
        priceText(dailyPrice) + "원";

    document.rentalForm.rental_days.value =
        days + "일";

    document.rentalForm.total_price.value =
        priceText(totalPrice) + "원";

    return true;

}

function rentalCheck(){

    if(calculateCost() == false){
        return false;
    }

    return confirm("대여를 신청하시겠습니까?");

}

</script>

</head>

<body>

<%@ include file="/common/header.jsp" %>

<div class="rental-container">

    <div class="sub-tab">

        <a href="rental_main.jsp" class="on">대여 신청</a>
        <a href="list.jsp">내 대여 내역</a>
        <span>대여 관리</span>

    </div>

    <h1>대여 신청</h1>

    <p class="page-desc">
        신청자 정보를 확인하고 필요한 모델과 기간을 선택하세요.
    </p>

    <form name="rentalForm" method="post" action="list.jsp"
        onsubmit="return rentalCheck()">

        <table class="layout-table" cellspacing="0">

            <tr>

                <td class="main-column">

                    <div class="rental-card">

                        <h2>신청자 정보</h2>

                        <p class="section-desc">
                            별도로 입력하지 않으면 기존 회원정보로 신청됩니다.
                        </p>

                        <table class="form-table">

                            <tr>

                                <th>이름</th>

                                <td>
                                    <input type="text"
                                        name="rental_name"
                                        maxlength="30"
                                        placeholder="<%=rdao.changeHtml(member.getName())%>">
                                </td>

                                <th>연락처</th>

                                <td>
                                    <input type="text"
                                        name="rental_phone"
                                        maxlength="20"
                                        placeholder="<%=rdao.changeHtml(member.getPhone())%>">
                                </td>

                            </tr>

                            <tr>

                                <th>이메일</th>

                                <td colspan="3">
                                    <input type="text"
                                        name="rental_email"
                                        class="wide"
                                        maxlength="50"
                                        placeholder="<%=rdao.changeHtml(member.getEmail())%>">
                                </td>

                            </tr>

                            <tr>

                                <th>주소</th>

                                <td colspan="3">
                                    <input type="text"
                                        name="rental_address"
                                        class="wide"
                                        maxlength="200"
                                        placeholder="<%=rdao.changeHtml(member.getAddress())%>">
                                </td>

                            </tr>

                        </table>

                    </div>

                    <div class="rental-card">

                        <h2>대여 정보</h2>

                        <table class="form-table">

                            <tr>

                                <th>모델</th>

                                <td colspan="3">

                                    <select name="rental_prod_num"
                                        onchange="clearCost()">

                                        <option value="">
                                            대여할 모델을 선택하세요
                                        </option>

                                        <%
                                            for(int i = 0;
                                                i < products.size(); i++){

                                                RentalBean rb = products.get(i);
                                        %>

                                            <option value="<%=rb.getRental_prod_num()%>">

                                                <%=rdao.changeHtml(rb.getModel_name())%>
                                                · 1일
                                                <%=df.format(rb.getDay_price())%>원

                                            </option>

                                        <%
                                            }
                                        %>

                                    </select>

                                </td>

                            </tr>

                            <tr>

                                <th>시작일</th>

                                <td>
                                    <input type="date"
                                        name="start_date"
                                        onchange="clearCost()">
                                </td>

                                <th>종료일</th>

                                <td>
                                    <input type="date"
                                        name="end_date"
                                        onchange="clearCost()">
                                </td>

                            </tr>

                            <tr>

                                <th>대여 방법</th>

                                <td colspan="3">

                                    <label class="choice">
                                        <input type="radio"
                                            name="rental_method"
                                            value="방문" checked>
                                        방문
                                    </label>

                                    <label class="choice">
                                        <input type="radio"
                                            name="rental_method"
                                            value="출장">
                                        출장
                                    </label>

                                    <label class="choice">
                                        <input type="radio"
                                            name="rental_method"
                                            value="배송">
                                        배송
                                    </label>

                                </td>

                            </tr>

                            <tr>

                                <th>요청사항</th>

                                <td colspan="3">

                                    <textarea name="rental_note"
                                        rows="4"
                                        maxlength="160"
                                        placeholder="필요한 요청사항을 적어 주세요. (선택)"></textarea>

                                </td>

                            </tr>

                        </table>

                        <div class="button-row">

                            <input type="button"
                                class="rental-btn"
                                value="비용 계산"
                                onclick="calculateCost()">

                            &nbsp;

                            <input type="submit"
                                class="rental-btn"
                                value="대여 신청하기">

                        </div>

                    </div>

                </td>

                <td class="side-column">

                    <div class="rental-card">

                        <h2>예상 대여 비용</h2>

                        <table class="price-table">

                            <tr>

                                <td>일일 대여료</td>

                                <td>
                                    <input type="text"
                                        name="daily_price"
                                        value="0원" readonly>
                                </td>

                            </tr>

                            <tr>

                                <td>대여 기간</td>

                                <td>
                                    <input type="text"
                                        name="rental_days"
                                        value="0일" readonly>
                                </td>

                            </tr>

                            <tr class="total-row">

                                <td>
                                    <b>총 대여 비용</b>
                                </td>

                                <td>
                                    <input type="text"
                                        name="total_price"
                                        class="total-price"
                                        value="0원" readonly>
                                </td>

                            </tr>

                        </table>

                    </div>

                    <div class="rental-card">

                        <h2>대여 안내</h2>

                        <p class="step">01 &nbsp; 정보 입력</p>

                        <p class="step">02 &nbsp; 비용 확인 및 신청</p>

                        <p class="step">03 &nbsp; 관리자 승인 및 수령</p>

                        <hr>

                        <p>
                            신청 후 내 대여 내역에서
                            상태를 확인할 수 있습니다.
                        </p>

                        <p class="muted">
                            일일 대여료와 대여 기간을 기준으로
                            총 대여 비용을 계산합니다.
                        </p>

                    </div>

                </td>

            </tr>

        </table>

    </form>

</div>

<%@ include file="/common/footer.jsp" %>

</body>
</html>