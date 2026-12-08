<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%><%@ page import="java.io.*, java.net.*, javax.xml.parsers.*, org.w3c.dom.*"%><%!
// JSON에 넣을 때 깨지는 문자 처리
String esc(String s) {
    if (s == null) return "";
    return s.replace("\\", "\\\\").replace("\"", "\\\"")
            .replace("\n", " ").replace("\r", " ").replace("\t", " ");
}
// <item> 안에서 태그 글자 꺼내기
String text(Element e, String tag) {
    NodeList n = e.getElementsByTagName(tag);
    return n.getLength() > 0 ? n.item(0).getTextContent() : "";
}
%><%
// 1) 검색어, 개수
String query = request.getParameter("query");
if (query == null || query.trim().equals("")) query = "IT";

int display = 5;
try { display = Integer.parseInt(request.getParameter("display")); } catch (Exception e) {}
if (display < 1 || display > 30) display = 5;

// 2) 구글 뉴스 RSS 주소 (한국어, 한국 기사)
String rssURL = "https://news.google.com/rss/search?q=" + URLEncoder.encode(query, "UTF-8")
              + "&hl=ko&gl=KR&ceid=KR:ko";

StringBuilder items = new StringBuilder();
String error = "";

try {
    HttpURLConnection con = (HttpURLConnection) new URL(rssURL).openConnection();
    con.setRequestProperty("User-Agent", "Mozilla/5.0");
    con.setConnectTimeout(5000);
    con.setReadTimeout(5000);

    // 3) XML 읽기
    DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
    f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
    Document doc = f.newDocumentBuilder().parse(con.getInputStream());

    NodeList list = doc.getElementsByTagName("item");

    // 4) JSON으로 만들기
    for (int i = 0; i < list.getLength() && i < display; i++) {
        Element it = (Element) list.item(i);
        if (i > 0) items.append(",");
        items.append("{")
             .append("\"title\":\"").append(esc(text(it, "title"))).append("\",")
             .append("\"link\":\"").append(esc(text(it, "link"))).append("\",")
             .append("\"pubDate\":\"").append(esc(text(it, "pubDate"))).append("\",")
             .append("\"source\":\"").append(esc(text(it, "source"))).append("\"")
             .append("}");
    }
} catch (Exception e) {
    error = e.toString();
}

out.print("{\"items\":[" + items + "], \"error\":\"" + esc(error) + "\"}");
%>