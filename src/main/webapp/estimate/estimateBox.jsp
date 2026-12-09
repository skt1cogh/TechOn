<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.EstimateItemBean"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 커뮤니티 글에 붙는 견적서 박스 (jsp:include로 사용, est_num 필요) --%>
<%
	String boxNum = request.getParameter("est_num");

	EstimateDao boxDao = EstimateDao.getInstance();
	EstimateBean boxBean = null;
	ArrayList<EstimateItemBean> boxItems = new ArrayList<EstimateItemBean>();

	if(boxNum != null && !boxNum.equals("")){
		boxBean = boxDao.getEstimate(Integer.parseInt(boxNum));
		boxItems = boxDao.getEstimateDetail(Integer.parseInt(boxNum));
	}

	DecimalFormat boxDf = new DecimalFormat("###,###");
%>
<style>
	.eb-box { border: 1px solid #e5e7eb; border-radius: 12px; padding: 18px 20px; margin: 20px 0; background-color: #f9fafb; }
	.eb-title { font-size: 16px; font-weight: 800; margin-bottom: 4px; }
	.eb-title span { font-size: 12px; font-weight: 700; color: white; background-color: #3b82f6; border-radius: 20px; padding: 2px 8px; margin-right: 6px; }
	.eb-table { width: 100%; border-collapse: collapse; margin-top: 12px; font-size: 14px; background-color: white; }
	.eb-table th { background-color: #f3f4f6; padding: 8px; border-bottom: 1px solid #e5e7eb; font-size: 13px; }
	.eb-table td { padding: 8px; border-bottom: 1px solid #f1f2f4; text-align: center; }
	.eb-table td.eb-name { text-align: left; }
	.eb-table td.eb-money { text-align: right; }
	.eb-total { text-align: right; margin-top: 12px; font-size: 15px; }
	.eb-total b { font-size: 20px; color: #1d4ed8; }
	.eb-empty { color: #9ca3af; font-size: 14px; }
</style>

<div class="eb-box">
<%
	if(boxBean == null){
%>
	<div class="eb-empty">삭제되었거나 없는 견적서입니다.</div>
<%
	}else{
%>
	<div class="eb-title"><span>견적서</span><%=boxBean.getEst_title() %></div>

	<table class="eb-table">
		<tr>
			<th>분류</th>
			<th>상품명</th>
			<th>제조사</th>
			<th>수량</th>
			<th>금액</th>
		</tr>
<%
		for(EstimateItemBean ib : boxItems){
			String cate = ib.getCategory_code();
			if(cate.equals("OPTION")){
				cate = "조립옵션";
			}else{
				cate = cate.toUpperCase();
			}
%>
		<tr>
			<td><%=cate %></td>
			<td class="eb-name"><%=ib.getProd_name() %></td>
			<td><%=ib.getCompany() %></td>
			<td><%=ib.getQty() %></td>
			<td class="eb-money"><%=boxDf.format(ib.getUnit_price() * ib.getQty()) %>원</td>
		</tr>
<%
		}
%>
	</table>

	<div class="eb-total">총 견적 금액 <b><%=boxDf.format(boxBean.getTotal_price()) %>원</b></div>
<%
	}
%>
</div>
