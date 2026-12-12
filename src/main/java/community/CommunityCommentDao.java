package community;

import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class CommunityCommentDao {

    private static final CommunityCommentDao dao =
        new CommunityCommentDao();

    private CommunityCommentDao() {
    }

    public static CommunityCommentDao getInstance() {
        return dao;
    }

    private Connection getConnection() throws Exception {

        Context initContext = new InitialContext();
        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        DataSource ds =
            (DataSource)envContext.lookup("jdbc/OracleDB");

        return ds.getConnection();
    }

    // 댓글 작성자 또는 관리자만 삭제 가능
    public int deleteComment(int comment_num, int board_num, int mem_num) {

        if(comment_num <= 0 || board_num <= 0 || mem_num <= 0){
            return 0;
        }

        String sql = "delete from board_comment bc "
            + "where bc.comment_num=? and bc.board_num=? "
            + "and exists (select 1 from community c "
            + "where c.board_num=bc.board_num and c.board_status='정상') "
            + "and (bc.mem_num=? or exists "
            + "(select 1 from members m where m.mem_num=? "
            + "and upper(m.role)='ADMIN'))";

        try (Connection conn = getConnection()) {

            conn.setAutoCommit(false);

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                pstmt.setInt(1, comment_num);
                pstmt.setInt(2, board_num);
                pstmt.setInt(3, mem_num);
                pstmt.setInt(4, mem_num);

                int cnt = pstmt.executeUpdate();

                conn.commit();
                return cnt;

            } catch (Exception e) {

                conn.rollback();
                throw e;
            }

        } catch (Exception e) {

            e.printStackTrace();
            return -1;
        }
    }
    // 댓글 수정: 작성자 본인만 가능 (관리자도 타인의 댓글은 수정 불가)
    public int updateComment(int comment_num, int board_num,
                             int mem_num, String content) {

        if(comment_num <= 0 || board_num <= 0 || mem_num <= 0
            || content == null || content.trim().isEmpty()
            || content.getBytes(StandardCharsets.UTF_8).length > 1000){
            return 0;
        }

        String sql = "update board_comment bc set content=? "
            + "where bc.comment_num=? and bc.board_num=? and bc.mem_num=? "
            + "and exists (select 1 from community c "
            + "where c.board_num=bc.board_num and c.board_status='정상')";

        try (Connection conn = getConnection()) {

            conn.setAutoCommit(false);

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                pstmt.setString(1, content);
                pstmt.setInt(2, comment_num);
                pstmt.setInt(3, board_num);
                pstmt.setInt(4, mem_num);

                int cnt = pstmt.executeUpdate();
                conn.commit();
                return cnt;

            } catch (Exception e) {
                conn.rollback();
                throw e;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }
}
