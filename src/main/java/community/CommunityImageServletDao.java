package community;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/community/image")
public class CommunityImageServletDao extends HttpServlet {

    private static final long serialVersionUID = 1L;

    public static Path uploadPath() {

        return Paths.get(
            "C:/workspace/TechOn/src/main/webapp/images/community"
        ).toAbsolutePath().normalize();
    }

    public static String imageType(Path path) throws IOException {

        if (!Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS)) {
            return null;
        }

        byte[] b = new byte[12];

        int n = 0;

        try (InputStream in = Files.newInputStream(path)) {

            while (n < b.length) {

                int read = in.read(b, n, b.length - n);

                if (read < 0) {
                    break;
                }

                n += read;
            }
        }

        if (n >= 8 && (b[0] & 255) == 137
            && b[1] == 80 && b[2] == 78
            && b[3] == 71 && b[4] == 13
            && b[5] == 10 && b[6] == 26
            && b[7] == 10) {

            return "image/png";
        }

        if (n >= 3 && (b[0] & 255) == 255
            && (b[1] & 255) == 216
            && (b[2] & 255) == 255) {

            return "image/jpeg";
        }

        if (n >= 6 && b[0] == 'G'
            && b[1] == 'I' && b[2] == 'F'
            && b[3] == '8'
            && (b[4] == '7' || b[4] == '9')
            && b[5] == 'a') {

            return "image/gif";
        }

        if (n >= 12 && b[0] == 'R'
            && b[1] == 'I' && b[2] == 'F'
            && b[3] == 'F' && b[8] == 'W'
            && b[9] == 'E' && b[10] == 'B'
            && b[11] == 'P') {

            return "image/webp";
        }

        return null;
    }

    public static String saveImage(Path tempFile) throws IOException {

        String type = imageType(tempFile);

        if (type == null) {
            throw new IOException("지원하지 않는 사진 형식");
        }

        String name = tempFile.getFileName().toString();

        if (name.contains("/")
            || name.contains("\\")
            || name.contains(":")) {

            throw new IOException("잘못된 파일명입니다.");
        }

        String lower = name.toLowerCase(Locale.ROOT);

        if (!(("image/jpeg".equals(type)
            && (lower.endsWith(".jpg") || lower.endsWith(".jpeg")))
            || ("image/png".equals(type) && lower.endsWith(".png"))
            || ("image/gif".equals(type) && lower.endsWith(".gif"))
            || ("image/webp".equals(type) && lower.endsWith(".webp")))) {

            throw new IOException("이미지 확장자가 올바르지 않습니다.");
        }

        Path root = uploadPath();

        Files.createDirectories(root);

        Path savePath = root.resolve(name).normalize();

        if (!root.equals(savePath.getParent())) {

            throw new IOException("잘못된 저장 경로입니다.");
        }

        if (Files.exists(savePath, LinkOption.NOFOLLOW_LINKS)) {

            throw new IOException("이미 존재하는 이미지 파일명입니다.");
        }

        Files.move(tempFile, savePath);

        System.out.println("이미지 저장 완료 : " + savePath);
        System.out.println("저장된 파일명 : " + name);

        return name;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response) throws IOException {

        int image_num = CommunityUtilDao.positiveInt(
            request.getParameter("image_num")
        );

        System.out.println("이미지 번호 : " + image_num);

        if (image_num == 0) {

            response.sendError(404);

            return;
        }

        HttpSession session = request.getSession(false);

        int mem_num = session == null
            ? 0 : CommunityUtilDao.memberNum(session);

        String name = CommunityDao.getInstance()
            .getImageName(image_num, mem_num);

        System.out.println("DB 이미지 파일명 : " + name);

        if (name == null
            || name.contains("/")
            || name.contains("\\")
            || name.contains(":")
            || name.equals(".")
            || name.equals("..")) {

            System.out.println("이미지 파일명 조회 실패");

            response.sendError(404);

            return;
        }

        Path root = uploadPath();

        Path path = root.resolve(name).normalize();

        System.out.println("이미지 저장 폴더 : " + root);
        System.out.println("이미지 조회 경로 : " + path);
        System.out.println("파일 존재 여부 : " + Files.exists(path));

        if (!root.equals(path.getParent())
            || !Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS)) {

            System.out.println("이미지 파일을 찾을 수 없습니다.");

            response.sendError(404);

            return;
        }

        String type = imageType(path);

        System.out.println("이미지 형식 : " + type);

        if (type == null) {

            response.sendError(404);

            return;
        }

        response.setContentType(type);

        response.setHeader(
            "X-Content-Type-Options", "nosniff"
        );

        response.setHeader(
            "Cache-Control", "no-store"
        );

        response.setContentLengthLong(Files.size(path));

        Files.copy(path, response.getOutputStream());

        System.out.println("이미지 출력 완료 : " + name);
    }
}