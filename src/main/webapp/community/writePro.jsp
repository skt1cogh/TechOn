<%@page import="java.io.File"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.util.UUID"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@page import="community.CommunityImageServletDao"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<jsp:useBean id="cb" class="community.CommunityBean"/>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num == 0){
%>

    <script>
        alert("게시물 작성은 로그인 후 작성 가능합니다.");
        history.back();
    </script>
 
<%
        return;
    }

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    int cnt = -1;

    String category = "";
    String image_name = null;
    byte[] image_data = null;
    String message = "게시글 등록에 실패했습니다.";

    Path tempDir = null;

    try {

        tempDir = Files.createTempDirectory("techon_");

        int maxSize = 10 * 1024 * 1024;

        MultipartRequest mr = new MultipartRequest(
            request,
            tempDir.toString(),
            maxSize,
            "UTF-8",
            new DefaultFileRenamePolicy()
        );

        category = mr.getParameter("category");

        String title = mr.getParameter("title");
        String content = mr.getParameter("content");
        String csrf = mr.getParameter("csrf");

        if(!CommunityUtilDao.validToken(session, csrf)){

            message = "잘못된 요청입니다.";

        }else if(!CommunityUtilDao.validCategory(category)){

            message = "게시판을 선택해주세요.";

        }else if(CommunityDao.getInstance().isAdminCategory(category)
            && !CommunityDao.getInstance().isAdmin(mem_num)){

            message = "관리자만 작성할 수 있는 게시판입니다.";

        }else if(!CommunityUtilDao.validText(title, 200)){

            message = "제목을 입력하거나 제목 길이를 줄여주세요.";

        }else if(!CommunityUtilDao.validText(content, 4000)){

            message = "내용을 입력하거나 본문 길이를 줄여주세요.";

        }else{

            File image = mr.getFile("image");

            boolean imageCheck = true;

            if(image != null){

                image_data = Files.readAllBytes(image.toPath());

                String type =
                    CommunityImageServletDao.imageType(image_data);

                if(type == null){

                    message = "지원하지 않는 사진 형식입니다.";

                    imageCheck = false;

                }else{

                    String ext = "image/jpeg".equals(type)
                        ? "jpg" : type.substring(6);

                    image_name =
                        UUID.randomUUID().toString() + "." + ext;
                }
            }

            if(imageCheck){

                cb.setMem_num(mem_num);
                cb.setCategory(category);
                cb.setTitle(title);
                cb.setContent(content);

                CommunityDao dao = CommunityDao.getInstance();

                cnt = dao.insertArticle(
                    cb, image_name, image_data);
            }
        }

    }catch(Exception e){

        e.printStackTrace();

        message = "게시글 등록 중 오류가 발생했습니다.";

    }finally{

        if(tempDir != null){

            File[] files = tempDir.toFile().listFiles();

            if(files != null){

                for(File file : files){

                    try {

                        Files.deleteIfExists(file.toPath());

                    }catch(Exception e){

                        e.printStackTrace();
                    }
                }
            }

            try {

                Files.deleteIfExists(tempDir);

            }catch(Exception e){

                e.printStackTrace();
            }
        }
    }

    if(cnt > 0){
%>

    <script>
        alert("게시글이 등록되었습니다.");
        location.href="boardList.jsp?category=<%=CommunityUtilDao.url(category)%>";
    </script>

<%
    }else{
%>

    <script>
        alert("<%=message%>");
        history.back();
    </script>

<%
    }
%>
