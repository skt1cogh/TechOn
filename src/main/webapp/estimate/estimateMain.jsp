<%@page import="product.SpecConfig"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.util.Vector"%>
<%@page import="java.util.ArrayList"%>
<%@page import="estimate.CartItem"%>
<%@page import="estimate.EstimateDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@include file="estimate_top.jsp"%>
<%--
	온라인 견적 (컴퓨존 온라인견적 화면 참고)
	위: 대분류 탭(PC부품/가전제품/모바일) → 중분류 버튼(CPU, 메인보드 ...)
	왼쪽: 상품 목록 (검색, 정렬, 페이지)   오른쪽: 내 견적 (수량 +/-, 삭제, 합계)

	카테고리는 파트 2의 product.SpecConfig에서 가져옴 → SpecConfig가 바뀌면 이 화면도 같이 바뀜
	주소 예) estimateMain.jsp?t=0&m=1  (t = 대분류 번호, m = 중분류 번호)
--%>
<jsp:useBean id="cart" class="estimate.CartBean" scope="session"/>
<%
	// ===== 1. 대분류 (PC부품, 가전제품, 모바일) =====
	String[] tops = SpecConfig.getTop();

	int t = 0;
	if(request.getParameter("t") != null){
		t = Integer.parseInt(request.getParameter("t"));
	}
	if(t < 0 || t >= tops.length){ // 이상한 번호가 오면 처음으로
		t = 0;
	}

	// ===== 2. 중분류 (cpu, mainboard ... / 세탁기, 청소기 ...) =====
	String[] mids = SpecConfig.getMiddle(tops[t]);

	// 화면에 보여줄 한글 이름 (PC부품은 코드가 영어라서 따로 정해 둠, 가전제품은 코드가 이미 한글)
	String[] pcCode = {"cpu", "mainboard", "ram", "ssd", "hdd", "vga", "power", "monitor", "keyboard", "mouse", "OPTION"};
	String[] pcName = {"CPU", "메인보드", "메모리", "SSD", "HDD", "그래픽카드", "파워", "모니터", "키보드", "마우스", "조립비/옵션"};

	ArrayList<String> midCode = new ArrayList<String>();
	ArrayList<String> midName = new ArrayList<String>();
	for(String code : mids){
		midCode.add(code);
	}
	if(tops[t].equals("PC부품")){
		midCode.add("OPTION"); // 조립비/OS 설치비는 PC부품 맨 끝에 붙임
	}
	for(String code : midCode){
		String name = code;                       // 기본은 코드 그대로 (세탁기, 청소기 ...)
		for(int i=0; i<pcCode.length; i++){
			if(pcCode[i].equals(code)){
				name = pcName[i];                 // cpu → CPU, mainboard → 메인보드
			}
		}
		midName.add(name);
	}

	int m = 0;
	if(request.getParameter("m") != null){
		m = Integer.parseInt(request.getParameter("m"));
	}
	if(m < 0 || m >= midCode.size()){
		m = 0;
	}

	// ===== 3. 검색어, 정렬 =====
	String keyword = request.getParameter("keyword");
	if(keyword == null){
		keyword = "";
	}
	String sort = request.getParameter("sort");
	if(sort == null){
		sort = "new";
	}

	// ===== 4. 상품 목록 + 페이지 (Minimall 게시판 list.jsp와 같은 방법) =====
	int pageSize = 5;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || pageNum.equals("null")){
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	EstimateDao edao = EstimateDao.getInstance();
	int count = 0;
	ArrayList<CartItem> plists = new ArrayList<CartItem>();
	String nowName = "";

	if(midCode.size() > 0){ // 모바일처럼 중분류가 아직 없으면 목록도 없음
		String cate = midCode.get(m);
		nowName = midName.get(m);
		count = edao.getProductCount(cate, keyword);
		if(count > 0){
			plists = edao.getProductList(cate, keyword, sort, startRow, endRow);
		}
	}

	// ===== 5. 오른쪽 내 견적 =====
	Vector<CartItem> clist = cart.getAllProducts();
	int total = 0;

	DecimalFormat df = new DecimalFormat("###,###");
	String ctx = request.getContextPath();
%>
<style>
	.page-title { margin-bottom: 20px; }

	/* 대분류 탭 */
	.top-tab { display: flex; border: 1px solid var(--border-light); border-radius: 10px; overflow: hidden; background: white; }
	.top-tab a { flex: 1; text-align: center; padding: 14px 0; font-weight: 700; color: #495057; border-right: 1px solid var(--border-light); }
	.top-tab a:last-child { border-right: none; }
	.top-tab a.on { background: var(--primary-gradient); color: white; }

	/* 중분류 버튼 */
	.mid-bar { margin: 16px 0 24px; padding: 14px 20px; background: #eef1f4; border-radius: 10px; }
	.mid-bar a { display: inline-block; margin: 4px 6px; padding: 5px 14px; border-radius: 20px; color: #495057; font-size: 15px; }
	.mid-bar a:hover { color: var(--primary-blue); }
	.mid-bar a.on { color: var(--primary-blue); border: 1px solid var(--primary-blue); background: white; font-weight: 700; }
	.mid-empty { color: var(--text-muted); }

	/* 왼쪽 상품 / 오른쪽 내 견적 */
	.builder { display: flex; gap: 24px; align-items: flex-start; }
	.prod-panel { flex: 1; }
	.my-panel { width: 440px; position: sticky; top: 70px; padding: 0; overflow: hidden; }

	/* 상품 목록 위쪽 (제목, 검색, 정렬) */
	.panel-head { display: flex; justify-content: space-between; align-items: center; padding-bottom: 16px; border-bottom: 1px solid var(--border-light); }
	.panel-head h3 { font-size: 20px; }
	.panel-head .count { color: #6c757d; font-size: 14px; }
	.search-form input[type=text] { width: 180px; padding: 7px 10px; border: 1px solid var(--border-light); border-radius: 6px; }
	.search-form select { padding: 7px 6px; border: 1px solid var(--border-light); border-radius: 6px; }

	/* 상품 한 줄 */
	.prod-row { display: flex; align-items: center; gap: 16px; padding: 18px 0; border-bottom: 1px solid var(--border-light); }
	.prod-img { width: 80px; height: 80px; object-fit: contain; border: 1px solid var(--border-light); border-radius: 8px; }
	.no-img { width: 80px; height: 80px; border-radius: 8px; background: #f1f3f5; color: #adb5bd;
		font-size: 12px; font-weight: 700; display: flex; align-items: center; justify-content: center; }
	.prod-info { flex: 1; }
	.prod-name { font-weight: 700; }
	.prod-spec { color: #868e96; font-size: 13px; margin-top: 4px; word-break: keep-all; }
	.prod-price { width: 100px; text-align: right; }
	.prod-price b { font-size: 16px; }
	.prod-btn { width: 90px; text-align: center; }
	.btn-add { width: 76px; padding: 7px 0; border: none; border-radius: 6px; background: var(--primary-blue); color: white; font-weight: 700; cursor: pointer; }
	.soldout { color: #e03131; font-weight: 700; font-size: 14px; }
	.empty { color: var(--text-muted); padding: 40px 0; text-align: center; }

	/* 페이지 번호 */
	.paging { text-align: center; margin-top: 20px; }
	.paging a { display: inline-block; min-width: 32px; padding: 5px 8px; margin: 0 2px; border: 1px solid var(--border-light); border-radius: 4px; }
	.paging a.on { background: var(--text-dark); color: white; border-color: var(--text-dark); }

	/* 오른쪽 내 견적 */
	.my-head { padding: 22px 24px; background: #eef5fd; border-bottom: 1px solid var(--border-light); }
	.my-head .label { color: #6c757d; font-size: 14px; }
	.my-head .price { font-size: 26px; font-weight: 800; color: var(--primary-blue); }
	.my-btns { margin-top: 12px; }
	.my-list { padding: 6px 24px 14px; max-height: 460px; overflow-y: auto; }
	.my-item { padding: 14px 0; border-bottom: 1px solid var(--border-light); }
	.my-item .cate { font-size: 12px; font-weight: 700; color: var(--primary-blue); }
	.my-item .name { font-weight: 600; font-size: 14px; }
	.my-item .row { display: flex; justify-content: space-between; align-items: center; margin-top: 8px; }
	.qty-box a, .qty-box span { display: inline-block; width: 28px; height: 28px; line-height: 26px; text-align: center;
		border: 1px solid var(--border-light); background: white; }
	.qty-box .off { color: #ced4da; }
	.qty-box .num { width: 40px; }
	.my-item .del { color: #adb5bd; margin-left: 10px; }
	.my-empty { color: var(--text-muted); padding: 30px 0; text-align: center; }
</style>
<script type="text/javascript">
	function resetCheck(){
		if(confirm('내 견적을 모두 지울까요?')){
			location.href = "cartDel.jsp?prod_num=all&t=<%=t %>&m=<%=m %>";
		}
	}
</script>

	<h2 class="page-title">온라인 견적</h2>

	<!-- ===== 대분류 탭 ===== -->
	<div class="top-tab">
	<%
		for(int i=0; i<tops.length; i++){
	%>
			<a href="estimateMain.jsp?t=<%=i %>" class="<%= i == t ? "on" : "" %>"><%=tops[i] %></a>
	<%
		}
	%>
	</div>

	<!-- ===== 중분류 버튼 ===== -->
	<div class="mid-bar">
	<%
		if(midCode.size() == 0){
	%>
			<span class="mid-empty"><%=tops[t] %> 카테고리는 준비 중입니다.</span>
	<%
		}
		for(int i=0; i<midCode.size(); i++){
	%>
			<a href="estimateMain.jsp?t=<%=t %>&m=<%=i %>" class="<%= i == m ? "on" : "" %>"><%=midName.get(i) %></a>
	<%
		}
	%>
	</div>

	<div class="builder">

		<!-- ===== 왼쪽: 상품 목록 ===== -->
		<div class="card prod-panel">
			<div class="panel-head">
				<div>
					<h3><%=nowName %></h3>
					<span class="count">총 <%=count %>건</span>
				</div>
				<form class="search-form" method="get" action="estimateMain.jsp">
					<input type="hidden" name="t" value="<%=t %>">
					<input type="hidden" name="m" value="<%=m %>">
					<input type="text" name="keyword" value="<%=keyword %>" placeholder="상품명 검색">
					<select name="sort">
						<option value="new" <% if(sort.equals("new")){ %>selected<% } %>>신상품순</option>
						<option value="low" <% if(sort.equals("low")){ %>selected<% } %>>낮은가격순</option>
						<option value="high" <% if(sort.equals("high")){ %>selected<% } %>>높은가격순</option>
						<option value="name" <% if(sort.equals("name")){ %>selected<% } %>>이름순</option>
					</select>
					<input type="submit" value="검색" class="btn-outline">
				</form>
			</div>
		<%
			if(count == 0){
		%>
				<p class="empty">등록된 상품이 없습니다.</p>
		<%
			}else{
				for(CartItem pb : plists){
					String spec = pb.getSpec_detail();
					if(spec == null){
						spec = "";
					}
					spec = spec.replace("#", " / "); // 소켓:AM5#메모리규격:DDR5 → 소켓:AM5 / 메모리규격:DDR5
		%>
				<div class="prod-row">
					<%
						if(pb.getProd_img() == null){ // 이미지 없으면 회색 상자
					%>
							<div class="no-img"><%=nowName %></div>
					<%
						}else{
					%>
							<!-- 이미지 폴더는 파트 2와 맞추기 (지금은 webapp/images 폴더 기준) -->
							<img src="<%=ctx %>/images/<%=pb.getProd_img() %>" class="prod-img">
					<%
						}
					%>
					<div class="prod-info">
						<div class="prod-name">[<%=pb.getCompany() %>] <%=pb.getProd_name() %></div>
						<div class="prod-spec"><%=spec %></div>
					</div>
					<div class="prod-price">
						<b><%=df.format(pb.getPrice()) %></b>원
					</div>
					<div class="prod-btn">
					<%
						if(pb.getStock() < 1){
					%>
							<span class="soldout">품절</span>
					<%
						}else{
					%>
							<form method="post" action="cartAdd.jsp">
								<input type="hidden" name="prod_num" value="<%=pb.getProd_num() %>">
								<input type="hidden" name="qty" value="1">
								<input type="hidden" name="t" value="<%=t %>">
								<input type="hidden" name="m" value="<%=m %>">
								<input type="hidden" name="pageNum" value="<%=currentPage %>">
								<input type="submit" value="담기" class="btn-add">
							</form>
					<%
						}
					%>
					</div>
				</div>
		<%
				}//for
			}//else
		%>

			<!-- 페이지 번호 -->
			<div class="paging">
			<%
				if(count > 0){
					int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
					int pageBlock = 10;
					int startPage = ((currentPage - 1) / pageBlock * pageBlock) + 1;
					int endPage = startPage + pageBlock - 1;
					if(endPage > pageCount){
						endPage = pageCount;
					}
					String link = "estimateMain.jsp?t=" + t + "&m=" + m + "&keyword=" + keyword + "&sort=" + sort + "&pageNum=";

					if(startPage > pageBlock){
			%>
						<a href="<%=link %><%=startPage - pageBlock %>">이전</a>
			<%
					}
					for(int i=startPage; i<=endPage; i++){
			%>
						<a href="<%=link %><%=i %>" class="<%= i == currentPage ? "on" : "" %>"><%=i %></a>
			<%
					}
					if(endPage < pageCount){
			%>
						<a href="<%=link %><%=startPage + pageBlock %>">다음</a>
			<%
					}
				}
			%>
			</div>
		</div>

		<!-- ===== 오른쪽: 내 견적 ===== -->
		<div class="card my-panel">
			<div class="my-head">
			<%
				for(CartItem item : clist){
					total += item.getTotalPrice();
				}
			%>
				<span class="label">총 견적금액</span>
				<div class="price"><%=df.format(total) %>원</div>
				<div class="my-btns">
					<a href="cartList.jsp" class="btn-primary">견적서 저장하러 가기 →</a>
					<input type="button" value="초기화" class="btn-outline" onclick="resetCheck()">
				</div>
			</div>

			<div class="my-list">
			<%
				if(clist.size() == 0){
			%>
					<p class="my-empty">왼쪽에서 상품을 담아 보세요.</p>
			<%
				}
				for(CartItem item : clist){
					String cname = item.getCategory_code();
					for(int i=0; i<pcCode.length; i++){
						if(pcCode[i].equals(cname)){
							cname = pcName[i];
						}
					}
			%>
					<div class="my-item">
						<div class="cate"><%=cname %></div>
						<div class="name"><%=item.getProd_name() %></div>
						<div class="row">
							<div class="qty-box">
							<%
								if(item.getQty() > 1){
							%>
									<a href="cartEdit.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() - 1 %>&t=<%=t %>&m=<%=m %>">-</a>
							<%
								}else{
							%>
									<span class="off">-</span>
							<%
								}
							%>
								<span class="num"><%=item.getQty() %></span>
								<a href="cartEdit.jsp?prod_num=<%=item.getProd_num() %>&qty=<%=item.getQty() + 1 %>&t=<%=t %>&m=<%=m %>">+</a>
							</div>
							<div>
								<b><%=df.format(item.getTotalPrice()) %>원</b>
								<a href="cartDel.jsp?prod_num=<%=item.getProd_num() %>&t=<%=t %>&m=<%=m %>" class="del">✕</a>
							</div>
						</div>
					</div>
			<%
				}//for
			%>
			</div>
		</div>

	</div>

<%@include file="estimate_bottom.jsp"%>
