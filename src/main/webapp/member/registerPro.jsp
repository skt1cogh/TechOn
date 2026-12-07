<%@page import="community.CommunityDao"%>
<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<jsp:useBean id="cb" class="community.CommunityBean"/>

<%
    if(session.getAttribute("mem_num") == null){
%>
        <script>
            alert("게시물 작성은 로그인 후 작성 가능합니다.");
            history.back();
        </script>
<%
        return;
    }

    int mem_num = ((Number)session.getAttribute("mem_num")).intValue();

    String uploadPath = "C:/TechOnUploads/community";

    File folder = new File(uploadPath);

    if(!folder.exists()){
        folder.mkdirs();
    }

    int maxSize = 10 * 1024 * 1024;

    MultipartRequest mr = new MultipartRequest(
        request,
        uploadPath,
        maxSize,
        "UTF-8",
        new DefaultFileRenamePolicy()
    );

    String category = mr.getParameter("category");
    String title = mr.getParameter("title");
    String content = mr.getParameter("content");
    String image_name = mr.getFilesystemName("image");

    if(category == null || category.trim().isEmpty()
        || title == null || title.trim().isEmpty()
        || content == null || content.trim().isEmpty()){

        File image = mr.getFile("image");

        if(image != null){
            image.delete();
        }
%>
        <script>
            alert("필수 항목을 입력해주세요.");
            history.back();
        </script>
<%
        return;
    }

    cb.setMem_num(mem_num);
    cb.setCategory(category);
    cb.setTitle(title);
    cb.setContent(content);

    CommunityDao dao = CommunityDao.getInstance();

    int cnt = dao.insertArticle(cb, image_name);

    if(cnt > 0){
%>
        <script>
            alert("게시글이 등록되었습니다.");
            location.href="boardList.jsp?category=<%=java.net.URLEncoder.encode(category, "UTF-8")%>";
        </script>
<%
    }else{

        File image = mr.getFile("image");

        if(image != null){
            image.delete();
        }
%>
        <script>
            alert("게시글 등록에 실패했습니다.");
            history.back();
        </script>
<%
    }
%>