<%@page import="estimate.OrderBean"%>
<%@page import="estimate.OrderDao"%>
<%@page import="estimate.OrderItemBean"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String pageNum = request.getParameter("pageNum");
    if (pageNum == null || pageNum.trim().isEmpty()) {
        pageNum = "1";
    }

    String encCate = URLEncoder.encode("주문내역", "UTF-8");

    int order_num = 0;
    try {
        order_num = Integer.parseInt(request.getParameter("order_num").trim());
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('잘못된 접근입니다.'); location.href='member_list.jsp?category=" + encCate + "';</script>");
        return;
    }

    OrderDao odao = OrderDao.getInstance();
    OrderBean ob = odao.selectOrderByNum(order_num);
    if (ob == null) {
        out.println("<script>alert('존재하지 않는 주문 내역입니다.'); location.href='member_list.jsp?category=" + encCate + "&pageNum=" + pageNum + "';</script>");
        return;
    }

    ArrayList<OrderItemBean> itemList = odao.selectOrderItems(order_num);

    String stat = (ob.getOrder_status() != null) ? ob.getOrder_status().trim() : "주문완료";
    String orderer = (ob.getMem_id() != null)
                   ? ob.getMem_name() + " (" + ob.getMem_id() + ")"
                   : "회원 #" + ob.getMem_num();

    DecimalFormat df = new DecimalFormat("#,###");
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    String orderDateStr = (ob.getOrder_date() != null) ? sdf.format(ob.getOrder_date()) : "-";
%>

<title>TechOn - 주문 상세 / 관리</title>

<%@ include file="admin_header.jsp" %>

<body>

<div class="admin-container">
    <main class="admin-main">
        <div class="content-body">
            <div class="detail-wrap">

                <div class="page-header">
                    <h1 class="page-title">주문 상세 / 관리</h1>
                    <div class="header-actions">
                        <button type="button" class="btn-outline"
                                onclick="location.href='<%=request.getContextPath()%>/admin/member_list.jsp?category=<%=encCate%>&pageNum=<%=pageNum%>'">
                            &larr; 목록으로
                        </button>
                    </div>
                </div>

                <form action="order_statusPro.jsp" method="post" class="detail-card">

                    <input type="hidden" name="pageNum" value="<%=pageNum%>">

                    <div class="info-grid">
                        <div class="form-group">
                            <label class="form-label">주문번호</label>
                            <input type="text" name="order_num" class="form-control" value="<%=ob.getOrder_num()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">주문일시</label>
                            <input type="text" class="form-control" value="<%=orderDateStr%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">주문 상태<span class="req">*</span></label>
                            <select name="order_status" class="form-control" autocomplete="off" required>
                                <option value="주문완료" <%= "주문완료".equals(stat) ? "selected" : "" %>>주문완료</option>
                                <option value="배송준비" <%= "배송준비".equals(stat) ? "selected" : "" %>>배송준비</option>
                                <option value="배송중" <%= "배송중".equals(stat) ? "selected" : "" %>>배송중</option>
                                <option value="배송완료" <%= "배송완료".equals(stat) ? "selected" : "" %>>배송완료</option>
                                <option value="주문취소" <%= "주문취소".equals(stat) ? "selected" : "" %>>주문취소</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label">총 결제금액</label>
                            <input type="text" class="form-control" value="<%=df.format(ob.getTotal_price())%>원" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">주문자 (회원번호: <%=ob.getMem_num()%>)</label>
                            <input type="text" class="form-control" value="<%=orderer%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">수령인</label>
                            <input type="text" class="form-control" value="<%=ob.getReceiver()%>" readonly>
                        </div>

                        <div class="form-group">
                            <label class="form-label">연락처</label>
                            <input type="text" class="form-control" value="<%=ob.getPhone()%>" readonly>
                        </div>

                        <div class="form-group full">
                            <label class="form-label">배송지 주소</label>
                            <input type="text" class="form-control" value="<%=ob.getAddress()%>" readonly>
                        </div>
                    </div>

                    <!-- 주문 상품 목록 -->
                    <div class="detail-bottom">
                        <label class="form-label">주문 상품 목록 (총 <%=itemList.size()%>종)</label>
                        <div class="table-card" style="margin-top: 8px;">
                            <table class="admin-table">
                                <thead>
                                    <tr>
                                        <th width="10%">상품번호</th>
                                        <th width="42%">상품명</th>
                                        <th width="16%">단가</th>
                                        <th width="12%">수량</th>
                                        <th width="20%">합계</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <%
                                    if (itemList.isEmpty()) {
                                %>
                                    <tr>
                                        <td colspan="5" class="empty-row">등록된 주문 상품이 없습니다.</td>
                                    </tr>
                                <%
                                    } else {
                                        for (OrderItemBean item : itemList) {
                                            String prodName = (item.getProd_name() != null)
                                                            ? item.getProd_name()
                                                            : "삭제된 상품 (#" + item.getProd_num() + ")";
                                            int subtotal = item.getUnit_price() * item.getQty();
                                %>
                                    <tr>
                                        <td><%=item.getProd_num()%></td>
                                        <td class="td-left"><%=prodName%></td>
                                        <td><%=df.format(item.getUnit_price())%>원</td>
                                        <td><%=item.getQty()%>개</td>
                                        <td><strong><%=df.format(subtotal)%>원</strong></td>
                                    </tr>
                                <%
                                        }
                                    }
                                %>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <div class="form-footer" style="justify-content: flex-end;">
                        <div class="footer-right">
                            <button type="button" class="btn-outline"
                                    onclick="location.href='<%=request.getContextPath()%>/admin/member_list.jsp?category=<%=encCate%>&pageNum=<%=pageNum%>'">취소</button>
                            <button type="submit" class="btn-primary">상태 저장</button>
                        </div>
                    </div>

                </form>

            </div>
        </div>
    </main>
</div>

</body>
</html>