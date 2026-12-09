package community;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/community/image")
public class CommunityImageServletDao extends HttpServlet {

    private static final long serialVersionUID = 1L;


    public static Path uploadPath() {

        return Paths.get(
            System.getProperty(
                "techon.upload.dir",
                "C:/TechOnUploads/community"
            )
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


    // 사진 내용(byte[])으로 사진 종류 확인
    public static String imageType(byte[] data) {

        if (data == null) {

            return null;
        }

        byte[] b = data;

        int n = data.length;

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

        String ext = "image/jpeg".equals(type)
            ? "jpg" : type.substring(6);

        String name = UUID.randomUUID().toString() + "." + ext;

        Files.createDirectories(uploadPath());

        Files.move(tempFile, uploadPath().resolve(name));

        return name;
    }


    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response) throws IOException {

        int image_num = CommunityUtilDao.positiveInt(
            request.getParameter("image_num"));

        if (image_num == 0) {

            response.sendError(404);

            return;
        }

        String name =
            CommunityDao.getInstance().getImageName(image_num);

        if (name == null
            || name.contains("/")
            || name.contains("\\")
            || name.contains(":")
            || name.equals(".")
            || name.equals("..")) {

            response.sendError(404);

            return;
        }

        Path root = uploadPath();

        Path path = root.resolve(name).normalize();

        if (!root.equals(path.getParent())
            || !Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS)) {

            response.sendError(404);

            return;
        }

        String type = imageType(path);

        if (type == null) {

            response.sendError(404);

            return;
        }

        response.setContentType(type);
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Cache-Control", "no-store");
        response.setContentLengthLong(Files.size(path));

        Files.copy(path, response.getOutputStream());
    }

}
