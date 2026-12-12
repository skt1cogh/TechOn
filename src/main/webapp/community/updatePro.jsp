<%@page import="java.io.File"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="community.CommunityDao"%>
<%@page import="community.CommunityBean"%>
<%@page import="community.CommunityUtilDao"%>
<%@page import="community.CommunityImageServletDao"%>
<%@page import="community.CommunityImageUpdateDao"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<jsp:useBean id="cb" class="community.CommunityBean"/>

<%
    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    int mem_num = CommunityUtilDao.memberNum(session);

    if(mem_num <= 0){
%>
    <script>
        alert("로그인 후 이용 가능합니다.");
        location.href="boardList.jsp";
    </script>
<%
        return;
    }

    int board_num = 0;
    int cnt = -1;
    String message = "게시글 수정에 실패했습니다.";
    Path tempDir = null;

    try{
        tempDir = Files.createTempDirectory("techon_update_");

        MultipartRequest mr = new MultipartRequest(
            request, tempDir.toString(), 10 * 1024 * 1024,
            "UTF-8", new DefaultFileRenamePolicy());

        board_num = CommunityUtilDao.positiveInt(mr.getParameter("board_num"));
        String title = mr.getParameter("title");
        String content = mr.getParameter("content");
        String csrf = mr.getParameter("csrf");

        if(board_num == 0 || !CommunityUtilDao.validToken(session, csrf)){
            message = "잘못된 요청입니다.";

        }else if(!CommunityUtilDao.validText(title, 200)
                || !CommunityUtilDao.validText(content, 4000)){
            message = "제목 또는 내용을 확인해주세요.";

        }else{
            CommunityBean original = CommunityDao.getInstance().getArticle(board_num);

            if(original == null || original.getMem_num() != mem_num){
                cnt = 0;
                message = "게시글이 존재하지 않거나 수정 권한이 없습니다.";

            }else{
                String[] deleteImages = mr.getParameterValues("delete_image");
                File image = mr.getFile("image");
                Path newImage = image == null ? null : image.toPath();

                if(newImage != null && CommunityImageServletDao.imageType(newImage) == null){
                    message = "지원하지 않는 사진 형식입니다.";

                }else{
                    // content.jsp에서 사용하는 /images/ URL과 동일한 실제 폴더
                    String realPath = application.getRealPath("/images");
                    Path imageRoot = realPath == null ? null : Paths.get(realPath);

                    cb.setBoard_num(board_num);
                    cb.setMem_num(mem_num);
                    cb.setTitle(title);
                    cb.setContent(content);

                    cnt = CommunityImageUpdateDao.getInstance().updateArticle(
                        cb, deleteImages, newImage, imageRoot);

                    if(cnt == 0){
                        message = "게시글이 존재하지 않거나 수정 권한이 없습니다.";
                    }
                }
            }
        }
    }catch(java.io.IOException e){
        e.printStackTrace();
        message = "사진 형식, 용량 또는 이미지 저장 경로를 확인해주세요.";
    }catch(Exception e){
        e.printStackTrace();
        message = "게시글 수정 중 오류가 발생했습니다.";
    }finally{
        if(tempDir != null){
            File[] files = tempDir.toFile().listFiles();
            if(files != null){
                for(File file : files){
                    try{ Files.deleteIfExists(file.toPath()); }
                    catch(Exception e){ e.printStackTrace(); }
                }
            }
            try{ Files.deleteIfExists(tempDir); }
            catch(Exception e){ e.printStackTrace(); }
        }
    }

    if(cnt > 0){
%>
    <script>
        alert("게시글이 수정되었습니다.");
        location.href="content.jsp?board_num=<%=board_num%>";
    </script>
<%
    }else if(cnt == 0){
%>
    <script>
        alert("게시글이 존재하지 않거나 수정 권한이 없습니다.");
        location.href="boardList.jsp";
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
