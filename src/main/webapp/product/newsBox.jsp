<%@ page pageEncoding="UTF-8"%>

<section class="news-wrap">

	<!-- 위: 한 줄 티커 (B) -->
	<div class="news-ticker">
		<span class="ticker-label">IT 속보</span>
		<div class="ticker-track">
			<ul id="newsTicker"><li class="news-empty">뉴스를 불러오는 중...</li></ul>
		</div>
	</div>

	<!-- 아래: 번호 리스트 (A) -->
	<div class="news-box">
		<div class="news-head">
			<h2>최신 IT 뉴스</h2>
			<span>Google 뉴스 제공</span>
		</div>
		<ul id="newsList">
			<li class="news-empty">뉴스를 불러오는 중...</li>
		</ul>
	</div>

</section>

<script type="text/javascript">
$(document).ready(function(){

	var keywords = ["그래픽카드", "CPU 신제품", "SSD"];   // 원하는 검색어
	var listCount   = 5;    // 아래 리스트에 보여줄 개수
	var tickerCount = 10;   // 위 티커에 흘려보낼 개수

	var allNews = [];
	var doneCount = 0;

	for(var k=0; k<keywords.length; k++){
		$.ajax({
			url : "<%=request.getContextPath()%>/product/newsApi.jsp",
			data : {query : keywords[k], display : 5},
			dataType : "json",
			cache : false,
			success : function(data){
				if(data.items){
					for(var i=0; i<data.items.length; i++){
						allNews.push(data.items[i]);
					}
				}
			},
			complete : function(){
				doneCount++;
				if(doneCount == keywords.length){ showNews(); }
			}
		});
	}

	function showNews(){
		// 최신순 정렬
		allNews.sort(function(a, b){ return new Date(b.pubDate) - new Date(a.pubDate); });

		var listHtml = "";
		var tickerHtml = "";
		var shown = "";
		var count = 0;

		for(var i=0; i<allNews.length && count<tickerCount; i++){
			var item = allNews[i];
			var link = item.link;
			if(shown.indexOf(link) != -1) continue;    // 중복 기사 건너뛰기
			shown += link + " ";

			// 제목 뒤 " - 언론사" 떼기
			var title = item.title;
			if(item.source && title.indexOf(" - " + item.source) != -1){
				title = title.substring(0, title.lastIndexOf(" - " + item.source));
			}
			title = title.replace(/</g, "&lt;").replace(/>/g, "&gt;");

			var d    = new Date(item.pubDate);
			var date = d.getFullYear() + "." + ("0"+(d.getMonth()+1)).slice(-2) + "." + ("0"+d.getDate()).slice(-2);
			var src  = item.source || "IT";

			var one = "";
			one += "<li><a href='" + link + "' target='_blank' rel='noopener'>";
			one += "<span class='news-tag'>" + src + "</span>";
			one += "<span class='news-title'>" + title + "</span>";
			one += "<span class='news-date'>" + date + "</span>";
			one += "</a></li>";

			tickerHtml += one;                          // 티커에는 전부
			if(count < listCount){ listHtml += one; }   // 리스트에는 앞에서부터 listCount개만
			count++;
		}

		if(listHtml == ""){
			listHtml = "<li class='news-empty'>뉴스를 불러오지 못했어요</li>";
			$("#newsTicker").html(listHtml);
		} else {
			$("#newsTicker").html(tickerHtml + tickerHtml);   // 두 번 이어 붙여서 끊김 없이 돌게
		}
		$("#newsList").html(listHtml);
	}

}); // 뉴스 document ready
</script>