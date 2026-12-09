<%@page import="java.io.File"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="community.CommunityDao"%>
<%@page import="estimate.EstimateBean"%>
<%@page import="estimate.EstimateDao"%>
<%@page import="community.CommunityUtilDao"%>
<%@page import="community.CommunityImageServletDao"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<jsp:useBean id="cb" class="community.CommunityBean"/>

<%
    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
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
    String message = "게시글 등록에 실패했습니다.";

    Path tempDir = null;

    try {

        tempDir = Files.createTempDirectory("techon_");

        MultipartRequest mr = new MultipartRequest(
            request,
            tempDir.toString(),
            10 * 1024 * 1024,
            "UTF-8",
            new DefaultFileRenamePolicy()
        );

        category = mr.getParameter("category");
        String title = mr.getParameter("title");
        String content = mr.getParameter("content");
        String csrf = mr.getParameter("csrf");

        CommunityDao dao = CommunityDao.getInstance();

        if(!CommunityUtilDao.validToken(session, csrf)){

            message = "잘못된 요청입니다.";

        }else if(!CommunityUtilDao.validCategory(category)){

            message = "게시판을 선택해주세요.";

        }else if(dao.isAdminCategory(category)
                && !dao.isAdmin(mem_num)){

            message = "관리자만 작성할 수 있는 게시판입니다.";

        }else if(!CommunityUtilDao.validText(title, 200)){

            message = "제목을 입력하거나 제목 길이를 줄여주세요.";

        }else if(!CommunityUtilDao.validText(content, 4000)){

            message = "내용을 입력하거나 본문 길이를 줄여주세요.";

        }else{

            File image = mr.getFile("image");
            boolean imageCheck = true;

            if(image != null){

                if(CommunityImageServletDao.imageType(image.toPath()) == null){

                    message = "지원하지 않는 사진 형식입니다.";
                    imageCheck = false;

                }else{

                    image_name = CommunityImageServletDao.saveImage(
                        image.toPath());
                }
            }

            if(imageCheck){

                cb.setMem_num(mem_num);
                cb.setCategory(category);
                cb.setTitle(title);
                cb.setContent(content);

                // [파트 3] 견적서 공유 : 내 견적서일 때만 연결
                int est_num = CommunityUtilDao.positiveInt(
                    mr.getParameter("est_num"));

                if(est_num > 0){

                    EstimateBean eb =
                        EstimateDao.getInstance().getEstimate(est_num);

                    if(eb != null && eb.getMem_num() == mem_num){
                        cb.setEst_num(est_num);
                    }
                }

                cnt = dao.insertArticle(cb, image_name);
            }
        }

    }catch(Exception e){

        e.printStackTrace();
        message = "게시글 등록 중 오류가 발생했습니다.";

    }finally{

        // 게시글 등록 실패 시 업로드된 이미지 삭제
        if(cnt <= 0 && image_name != null){

            try{
                Files.deleteIfExists(
                    CommunityImageServletDao.uploadPath().resolve(image_name));
            }catch(Exception e){
                e.printStackTrace();
            }
        }

        // 임시 파일 및 폴더 삭제
        if(tempDir != null){

            File[] files = tempDir.toFile().listFiles();

            if(files != null){
                for(File file : files){
                    try{
                        Files.deleteIfExists(file.toPath());
                    }catch(Exception e){
                        e.printStackTrace();
                    }
                }
            }

            try{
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
