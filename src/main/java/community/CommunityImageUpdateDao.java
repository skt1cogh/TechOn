package community;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class CommunityImageUpdateDao {

    private static final CommunityImageUpdateDao dao =
        new CommunityImageUpdateDao();

    private CommunityImageUpdateDao() {
    }

    public static CommunityImageUpdateDao getInstance() {
        return dao;
    }

    private Connection getConnection() throws Exception {
        Context init = new InitialContext();
        Context env = (Context)init.lookup("java:comp/env");
        DataSource ds = (DataSource)env.lookup("jdbc/OracleDB");
        return ds.getConnection();
    }

    private boolean validName(String name) {
        return name != null && !name.trim().isEmpty()
            && !name.contains("/") && !name.contains("\\")
            && !name.contains(":") && !name.equals(".")
            && !name.equals("..");
    }

    // 실제 images 폴더에 저장할 새 파일명 생성 (확장자는 파일 내용 기준)
    private String extension(Path image) throws IOException {
        String type = CommunityImageServletDao.imageType(image);
        if ("image/jpeg".equals(type)) return ".jpg";
        if ("image/png".equals(type)) return ".png";
        if ("image/gif".equals(type)) return ".gif";
        if ("image/webp".equals(type)) return ".webp";
        throw new IOException("지원하지 않는 사진 형식입니다.");
    }

    // 제목, 내용, 기존 첨부 삭제, 새 첨부 등록을 하나의 DB 트랜잭션으로 처리
    public int updateArticle(CommunityBean cb, String[] deleteImages,
                             Path newImage, Path imageRoot) throws Exception {

        if (cb.getBoard_num() <= 0 || cb.getMem_num() <= 0) return 0;

        String ext = newImage == null ? null : extension(newImage);
        Set<String> removed = new LinkedHashSet<String>();
        Path newFile = null;
        boolean committed = false;
        boolean commitStarted = false;

        if (newImage != null || (deleteImages != null && deleteImages.length > 0)) {
            if (imageRoot == null) throw new IOException("이미지 폴더를 확인할 수 없습니다.");
            imageRoot = imageRoot.toAbsolutePath().normalize();
        }

        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 작성자만 수정할 수 있고 차단·삭제 상태는 수정 불가.
                // UPDATE가 게시글 행을 잠가 동일 게시글의 동시 수정을 직렬화한다.
                String sql = "update community set title=?, content=? "
                    + "where board_num=? and mem_num=? and board_status='정상'";

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setString(1, cb.getTitle());
                    pstmt.setString(2, cb.getContent());
                    pstmt.setInt(3, cb.getBoard_num());
                    pstmt.setInt(4, cb.getMem_num());
                    if (pstmt.executeUpdate() != 1) {
                        conn.rollback();
                        return 0;
                    }
                }

                // 요청에 포함된 파일명 중 해당 게시글에 실제 등록된 것만 삭제.
                if (deleteImages != null) {
                    sql = "delete from board_image where board_num=? and image_name=?";
                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        for (String name : deleteImages) {
                            if (!validName(name)) continue;
                            pstmt.setInt(1, cb.getBoard_num());
                            pstmt.setString(2, name);
                            if (pstmt.executeUpdate() > 0) removed.add(name);
                        }
                    }
                }

                if (newImage != null) {
                    Files.createDirectories(imageRoot);
                    if (!Files.isDirectory(imageRoot, LinkOption.NOFOLLOW_LINKS)) {
                        throw new IOException("이미지 폴더가 올바르지 않습니다.");
                    }
                    String name = UUID.randomUUID().toString() + ext;
                    Path target = imageRoot.resolve(name);
                    // 기존 파일을 덮어쓰지 않음
                    Files.copy(newImage, target);
                    newFile = target;

                    sql = "insert into board_image (image_num, board_num, image_name) "
                        + "values(seq_board_image.nextval,?,?)";
                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        pstmt.setInt(1, cb.getBoard_num());
                        pstmt.setString(2, name);
                        if (pstmt.executeUpdate() != 1) {
                            throw new SQLException("첨부 사진 등록 실패");
                        }
                    }
                }

                commitStarted = true;
                conn.commit();
                committed = true;

            } catch (Exception e) {
                try {
                    conn.rollback();
                    // 커밋 시도 자체가 실패했다면 결과가 불명확할 수 있으므로 파일 보존.
                    if (!commitStarted && newFile != null) Files.deleteIfExists(newFile);
                } catch (Exception cleanup) {
                    e.addSuppressed(cleanup);
                }
                throw e;
            }

            // DB 성공 이후에만 기존 물리 파일 정리. 다른 게시글에서 사용 중이면 유지.
            for (String name : removed) {
                try {
                    deleteUnusedImage(conn, imageRoot, name);
                } catch (Exception e) {
                    // 첨부 삭제는 이미 완료됨. 파일 정리 실패가 DB 수정 실패로 바뀌지 않게 함.
                    e.printStackTrace();
                }
            }
        } catch (Exception e) {
            if (!committed) throw e;
            e.printStackTrace();
        }

        return 1;
    }

    private void deleteUnusedImage(Connection conn, Path root, String name)
            throws Exception {

        // 공유 images 폴더의 로고, 상품 이미지, 원본 이름 사진은 안전상 물리 삭제하지 않음.
        // 커뮤니티 업로드가 생성하는 UUID 이름의 파일만 정리 대상.
        if (root == null || !validName(name)
            || !name.matches("(?i)[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\\.(jpg|jpeg|png|gif|webp)")) {
            return;
        }
        String sql = "select 1 from board_image where image_name=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, name);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) return;
            }
        }
        Path file = root.resolve(name).normalize();
        if (root.equals(file.getParent())
            && Files.isRegularFile(file, LinkOption.NOFOLLOW_LINKS)) {
            Files.deleteIfExists(file);
        }
    }
}
