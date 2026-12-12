<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css?v=13">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/searchProduct.css?v=9">
<style type="text/css">
	/* 상품 표 안의 링크만 (헤더에는 적용 안 되게) */
	.prod-tbl a, .prod-tbl a:visited { color: inherit; text-decoration: none; }
</style>

<%
	request.setCharacterEncoding("UTF-8");

	// 메인에서 넘어온 값 (목록은 JS가 ajax로 불러옴)
	String keyword = request.getParameter("keyword");
	if (keyword == null) keyword = "";

	String pc = request.getParameter("pc");
	String startMiddle = "pc".equals(pc) ? "pc" : "";

	// 검색어에 따옴표가 있어도 JS / HTML이 깨지지 않게
	String keywordJs   = keyword.replace("\\", "\\\\").replace("\"", "\\\"");
	String keywordHtml = keyword.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;");
%>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<%-- [가격] 슬라이더용 jQuery UI --%>
<link rel="stylesheet" href="https://code.jquery.com/ui/1.13.2/themes/base/jquery-ui.css">
<script src="https://code.jquery.com/ui/1.13.2/jquery-ui.min.js"></script>

<script type="text/javascript">
$(document).ready(function(){

	var middle = "<%=startMiddle%>";   // 카테고리 (PC본체로 들어오면 pc)
	var middleName = "";
	var s = "<%=keywordJs%>";          // 검색어 (쉼표로 여러 개 가능)
	var filterList = "";               // 체크한 스펙 "소켓:AM5|코어:8코어"
	var page = 1;                      // 현재 페이지

	// [가격]
	var PRICE_MAX = 5000000;           // 바 끝값 (500만 원, 끝까지 밀면 상한 없음)
	var minPrice = 0;
	var maxPrice = 0;                  // 0 = 상한 없음


	// ===== 목록 불러오기 : 처음 / 필터 검색 / 정렬 / 가격 / 번호 클릭 전부 여기로 =====
	function loadList(){
		$.ajax({
			url : "searchProductFilter.jsp",
			data : { category : middle,
			         spec : filterList,
			         search : s,
			         sort : $("select[name=sort]").val(),
			         pageNum : page,
			         minPrice : minPrice,      // [가격]
			         maxPrice : maxPrice },    // [가격]
			success : function(result){
				$("#allProduct").html(result);

				// 결과 JSP가 보낸 페이지 정보 읽기
				var info = $("#pageInfo");
				var count = Number(info.attr("data-count"));
				var pageCount = Number(info.attr("data-pagecount"));
				page = Number(info.attr("data-page"));
				info.remove();

				$("#resultCount").text(count + "개");
				if (count == 0) {
					$("#allProduct").html("<tr><td colspan='7' class='sp-empty'>검색 결과가 없습니다.</td></tr>");
				}
				makePager(pageCount);
			}
		});
	}


	// ===== 번호 버튼 만들기 (10개씩 묶음 + 이전/다음) =====
	function makePager(pageCount){
		if (pageCount <= 1) {
			$("#pager").empty();
			return;
		}

		var block = 10;
		var startPage = Math.floor((page - 1) / block) * block + 1;
		var endPage = startPage + block - 1;
		if (endPage > pageCount) endPage = pageCount;

		var html = "";
		if (startPage > 1) {
			html += "<button type='button' class='pg' value='" + (startPage - 1) + "'>이전</button>";
		}
		for (var i = startPage; i <= endPage; i++) {
			if (i == page) html += "<button type='button' class='pg on' value='" + i + "'>" + i + "</button>";
			else           html += "<button type='button' class='pg' value='" + i + "'>" + i + "</button>";
		}
		if (endPage < pageCount) {
			html += "<button type='button' class='pg' value='" + (endPage + 1) + "'>다음</button>";
		}
		$("#pager").html(html);
	}


	// ===== [가격] 슬라이더 =====
	function showPrice(min, max){
		if (min == 0 && max >= PRICE_MAX) {
			$("#priceText").text("전체");
			return;
		}
		var a = min.toLocaleString() + "원";
		var b = (max >= PRICE_MAX) ? PRICE_MAX.toLocaleString() + "원 이상" : max.toLocaleString() + "원";
		$("#priceText").text(a + " ~ " + b);
	}

	$("#priceSlider").slider({
		range: true,                     // 손잡이 2개
		min: 0,
		max: PRICE_MAX,
		step: 50000,                     // 5만 원 단위
		values: [0, PRICE_MAX],
		slide: function(e, ui){          // 움직이는 동안 글자만 바뀜
			showPrice(ui.values[0], ui.values[1]);
		},
		stop: function(e, ui){           // 손을 떼면 바로 검색
			minPrice = ui.values[0];
			maxPrice = (ui.values[1] >= PRICE_MAX) ? 0 : ui.values[1];
			page = 1;
			loadList();
		}
	});


	// ===== 카테고리 버튼 : 세부조건 불러오기 =====
	$(".cate_btn").click(function(){
		$(".cate_btn").removeClass("on");
		$(this).addClass("on");

		middle = $(this).val();
		middleName = $(this).text();

		$.ajax({
			url : "mainFilterPro.jsp",
			data : { middle : middle, middleName : middleName },
			success : function(result){
				$("#mainFilterBody").html(result).show();
				$("#mainFilter").show();
			}
		});
	});


	// ===== 필터 검색 =====
	$("#filterSearch").click(function(){
		filterList = "";
		$(".value_checkbox:checked").each(function(){
			if (filterList != "") filterList += "|";
			filterList += $(this).attr("name") + ":" + $(this).val();
		});

		s = $("input[name=keyword]").val().trim();
		page = 1;
		$("#resultTitle").text("검색 결과");
		loadList();
	});


	// ===== 검색창에서 Enter = 필터 검색 =====
	$("input[name=keyword]").on("keydown", function(e){
		if (e.key === "Enter") {
			e.preventDefault();
			$("#filterSearch").click();
		}
	});


	// ===== 정렬 =====
	$("select[name=sort]").on("change", function(){
		page = 1;
		loadList();
	});


	// ===== 번호 클릭 =====
	$(document).on("click", "#pager .pg", function(){
		page = Number($(this).val());
		loadList();
		$("html, body").scrollTop(0);
	});


	// ===== 초기화 : 조건 비우기 =====
	$("#filterReset").click(function(){
		$(".cate_btn").removeClass("on");
		$("input[name=keyword]").val("");
		$(".value_checkbox").prop("checked", false);
		$("#mainFilterBody").empty().hide();
		$("select[name=sort]").val("");

		middle = "";
		middleName = "";
		filterList = "";
		s = "";
		page = 1;

		// [가격] 슬라이더도 처음으로
		minPrice = 0;
		maxPrice = 0;
		$("#priceSlider").slider("values", [0, PRICE_MAX]);
		showPrice(0, PRICE_MAX);
	});


	loadList();   // 처음 열릴 때 1페이지

}); // document ready
</script>

<%@ include file="/common/header.jsp" %>

<div class="sp-layout">

	<!-- ========== 왼쪽 : 검색 + 가격 + 카테고리 + 스펙 필터 ========== -->
	<aside class="sp-side">

		<div class="sp-box sp-finder">

			<%-- [쉼표] 안내 문구 --%>
			<div class="em-search-box sp-search">
				<input type="search" name="keyword" value="<%=keywordHtml%>" placeholder="여러 개는 쉼표로 (예: 4TB, 8TB)" aria-label="검색어">
			</div>

			<%-- [가격] 슬라이더 --%>
			<div class="sp-price">
				<h2 class="sp-box-title">가격</h2>
				<div id="priceSlider"></div>
				<p class="sp-price-text" id="priceText">전체</p>
			</div>

			<!-- 카테고리 -->
			<h2 class="sp-box-title sp-finder-title">카테고리</h2>

			<button value="pc" class="cate_btn pc-btn">PC본체</button>

			<details class="sp-acc" open>
				<summary>PC부품</summary>
				<div class="sp-sub">
					<button value="cpu" class="cate_btn">CPU</button>
					<button value="mainboard" class="cate_btn">메인보드</button>
					<button value="ram" class="cate_btn">메모리</button>
					<button value="ssd" class="cate_btn">SSD</button>
					<button value="hdd" class="cate_btn">HDD</button>
					<button value="gpu" class="cate_btn">그래픽카드</button>
					<button value="power" class="cate_btn">파워</button>
					<button value="monitor" class="cate_btn">모니터</button>
					<button value="keyboard" class="cate_btn">키보드</button>
					<button value="mouse" class="cate_btn">마우스</button>
				</div>
			</details>

			<details class="sp-acc">
				<summary>가전제품</summary>
				<div class="sp-sub">
					<button value="washer" class="cate_btn">세탁기</button>
					<button value="vacuum" class="cate_btn">청소기</button>
					<button value="fridge" class="cate_btn">냉장고</button>
					<button value="microwave" class="cate_btn">전자레인지</button>
					<button value="tv" class="cate_btn">TV</button>
					<button value="ricecooker" class="cate_btn">밥솥</button>
				</div>
			</details>

			<details class="sp-acc">
				<summary>모바일</summary>
				<div class="sp-sub">
					<button value="phone" class="cate_btn">휴대폰</button>
					<button value="tablet" class="cate_btn">태블릿</button>
					<button value="smartwatch" class="cate_btn">스마트워치</button>
					<button value="laptop" class="cate_btn">노트북</button>
					<button value="earbuds" class="cate_btn">이어버드</button>
				</div>
			</details>
		</div>

		<!-- 스펙 필터 (카테고리 누르면 나타남) -->
		<div id="mainFilter" class="sp-box sp-spec">
			<div id="mainFilterBody"></div>
			<div class="sp-spec-btns">
				<button type="button" class="sp-btn-apply" id="filterSearch">필터 검색</button>
				<button type="button" class="sp-btn-ghost" id="filterReset">초기화</button>
			</div>
		</div>
	</aside>

	<!-- ========== 오른쪽 : 결과 ========== -->
	<section class="sp-main">
		<div class="sp-table-wrap">
			<table class="prod-tbl">
				<caption>
					<span id="resultTitle">
						<% if ("pc".equals(pc)) { %>PC본체<% } else { %>'<span class="sp-kw"><%=keywordHtml%></span>' 검색 결과<% } %>
					</span>
					<small class="sp-count" id="resultCount"></small>

					<select name="sort" class="prod-sort">
						<option value="">정렬</option>
						<option value="new">최신등록순</option>
						<option value="expensive">가격높은순</option>
						<option value="cheap">가격낮은순</option>
					</select>
				</caption>
				<thead>
				<tr>
					<td>카테고리</td>
					<td>상품명</td>
					<td>제조사</td>
					<td>가격</td>
					<td>세부스펙</td>
					<td>이미지</td>
					<td>구매</td>
				</tr>
				</thead>
				<tbody id="allProduct"></tbody>   <%-- 목록은 loadList()가 채움 --%>
			</table>

			<div id="pager" class="sp-pager"></div>   <%-- 페이지 번호 --%>
		</div>
	</section>
</div>

<%-- 오른쪽 장바구니 칸 --%>
<jsp:include page="/estimate/cartAside.jsp"/>