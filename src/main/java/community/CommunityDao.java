package community;

import java.io.ByteArrayInputStream;
import java.io.InputStream;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class CommunityDao {

    private static final CommunityDao dao = new CommunityDao();

    public static CommunityDao getInstance() {
        return dao;
    }

    private CommunityDao() {
    }

    private Connection getConnection() throws Exception {

        Context initContext = new InitialContext();

        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        DataSource ds =
            (DataSource)envContext.lookup("jdbc/OracleDB");

        return ds.getConnection();
    }

    private CommunityBean makeBean(ResultSet rs) throws SQLException {

        CommunityBean cb = new CommunityBean();

        cb.setBoard_num(rs.getInt("board_num"));
        cb.setMem_num(rs.getInt("mem_num"));
        cb.setNickname(rs.getString("nickname"));
        cb.setCategory(rs.getString("category"));

        int est_num = rs.getInt("est_num");

        cb.setEst_num(rs.wasNull() ? null : Integer.valueOf(est_num));
        cb.setTitle(rs.getString("title"));
        cb.setContent(rs.getString("content"));
        cb.setView_count(rs.getInt("view_count"));
        cb.setLike_count(rs.getInt("actual_like_count"));
        cb.setReg_date(rs.getDate("reg_date"));

        return cb;
    }

    private static final String SELECT_BOARD =
        "select c.*, m.nickname, "
        + "(select count(*) from board_like l "
        + "where l.board_num=c.board_num) actual_like_count "
        + "from community c join members m "
        + "on c.mem_num=m.mem_num ";


    public int insertArticle(CommunityBean cb, String image_name,
                             byte[] image_data) {

        try (Connection conn = getConnection()) {

            conn.setAutoCommit(false);

            try {

                int board_num;

                String sql = "select seq_community.nextval from dual";

                try (PreparedStatement pstmt = conn.prepareStatement(sql);
                     ResultSet rs = pstmt.executeQuery()) {

                    if (!rs.next()) {
                        throw new SQLException("게시글 번호 생성 실패");
                    }

                    board_num = rs.getInt(1);
                }

                sql = "insert into community "
                    + "(board_num, mem_num, category, est_num, title, content) "
                    + "values(?,?,?,?,?,?)";

                int cnt;

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                    pstmt.setInt(1, board_num);
                    pstmt.setInt(2, cb.getMem_num());
                    pstmt.setString(3, cb.getCategory());

                    if (cb.getEst_num() == null) {
                        pstmt.setNull(4, Types.NUMERIC);
                    } else {
                        pstmt.setInt(4, cb.getEst_num());
                    }

                    pstmt.setString(5, cb.getTitle());
                    pstmt.setString(6, cb.getContent());

                    cnt = pstmt.executeUpdate();
                }

                if (cnt != 1) {
                    throw new SQLException("게시글 저장 실패");
                }

                if (image_name != null) {

                    sql = "insert into board_image "
                        + "(image_num, board_num, image_name, image_data) "
                        + "values(seq_board_image.nextval,?,?,?)";

                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                        pstmt.setInt(1, board_num);
                        pstmt.setString(2, image_name);

                        if (image_data != null && image_data.length > 0) {
                            pstmt.setBlob(3,
                                new ByteArrayInputStream(image_data),
                                image_data.length);
                        } else {
                            // 사진 파일은 폴더에 저장하고 이름만 남기는 경우
                            pstmt.setNull(3, Types.BLOB);
                        }

                        pstmt.executeUpdate();
                    }
                }

                conn.commit();

                cb.setBoard_num(board_num);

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


    public int insertArticle(CommunityBean cb) {

        return insertArticle(cb, null, null);
    }


    // 사진 파일 이름만 저장 (writePro.jsp에서 사용)
    public int insertArticle(CommunityBean cb, String image_name) {

        return insertArticle(cb, image_name, null);
    }


    public ArrayList<CommunityBean> getArticles(String category) {

        return getArticles(category, null);
    }


    public ArrayList<CommunityBean> getArticles(String category, String search) {

        ArrayList<CommunityBean> lists =
            new ArrayList<CommunityBean>();

        boolean hot = "hot".equals(category);

        boolean filter = category != null
            && !category.isEmpty() && !hot;

        boolean keyword = search != null
            && !search.trim().isEmpty();

        String sql = SELECT_BOARD + "where 1=1 ";

        if (filter) {
            sql += "and c.category=? ";
        }

        if (keyword) {
            sql += "and (instr(lower(c.title),lower(?))>0 "
                + "or instr(lower(c.content),lower(?))>0) ";
        }

        if (hot) {
            sql += "order by actual_like_count desc, "
                + "c.view_count desc, c.board_num desc";
        } else {
            sql += "order by c.board_num desc";
        }

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            int i = 1;

            if (filter) {
                pstmt.setString(i++, category);
            }

            if (keyword) {
                pstmt.setString(i++, search.trim());
                pstmt.setString(i, search.trim());
            }

            try (ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {
                    lists.add(makeBean(rs));
                }
            }

            return lists;

        } catch (Exception e) {

            throw new IllegalStateException("게시글 목록 조회 실패", e);
        }
    }


    public CommunityBean getArticle(int board_num) {

        String sql = SELECT_BOARD + "where c.board_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                return rs.next() ? makeBean(rs) : null;
            }

        } catch (Exception e) {

            throw new IllegalStateException("게시글 조회 실패", e);
        }
    }


    public void increaseViewCount(int board_num) {

        String sql = "update community "
            + "set view_count=nvl(view_count,0)+1 "
            + "where board_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);

            pstmt.executeUpdate();

        } catch (Exception e) {

            throw new IllegalStateException("조회수 증가 실패", e);
        }
    }


    public int updateArticle(CommunityBean cb) {

        String sql = "update community "
            + "set title=?, content=? "
            + "where board_num=? and mem_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, cb.getTitle());
            pstmt.setString(2, cb.getContent());
            pstmt.setInt(3, cb.getBoard_num());
            pstmt.setInt(4, cb.getMem_num());

            return pstmt.executeUpdate();

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


    public int deleteArticle(int board_num, int mem_num) {

        String sql = "delete from community "
            + "where board_num=? "
            + "and (mem_num=? or exists "
            + "(select 1 from members m "
            + "where m.mem_num=? and upper(m.role)='ADMIN'))";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);
            pstmt.setInt(2, mem_num);
            pstmt.setInt(3, mem_num);

            return pstmt.executeUpdate();

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


    public ArrayList<Integer> getImageNums(int board_num) {

        ArrayList<Integer> lists = new ArrayList<Integer>();

        String sql = "select image_num from board_image "
            + "where board_num=? order by image_num";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {

                    lists.add(rs.getInt("image_num"));
                }
            }

            return lists;

        } catch (Exception e) {

            throw new IllegalStateException("사진 조회 실패", e);
        }
    }


    public String getImageName(int image_num) {

        String sql = "select image_name from board_image "
            + "where image_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, image_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                return rs.next() ? rs.getString("image_name") : null;
            }

        } catch (Exception e) {

            throw new IllegalStateException("사진 파일명 조회 실패", e);
        }
    }


    public byte[] getImageData(int image_num) {

        String sql = "select image_data from board_image "
            + "where image_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, image_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                if (rs.next()) {

                    try (InputStream in =
                             rs.getBinaryStream("image_data")) {

                        if (in != null) {

                            return in.readAllBytes();
                        }
                    }
                }

                return null;
            }

        } catch (Exception e) {

            throw new IllegalStateException("사진 조회 실패", e);
        }
    }


    public boolean hasLiked(int board_num, int mem_num) {

        String sql = "select 1 from board_like "
            + "where board_num=? and mem_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);
            pstmt.setInt(2, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                return rs.next();
            }

        } catch (Exception e) {

            throw new IllegalStateException("좋아요 조회 실패", e);
        }
    }


    public int toggleLike(int board_num, int mem_num) {

        try (Connection conn = getConnection()) {

            conn.setAutoCommit(false);

            try {

                String sql = "select board_num from community "
                    + "where board_num=? for update";

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                    pstmt.setInt(1, board_num);

                    try (ResultSet rs = pstmt.executeQuery()) {

                        if (!rs.next()) {

                            conn.rollback();

                            return -1;
                        }
                    }
                }

                int deleted;

                sql = "delete from board_like "
                    + "where board_num=? and mem_num=?";

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                    pstmt.setInt(1, board_num);
                    pstmt.setInt(2, mem_num);

                    deleted = pstmt.executeUpdate();
                }

                if (deleted == 0) {

                    sql = "insert into board_like "
                        + "(like_num, board_num, mem_num) "
                        + "values(seq_board_like.nextval,?,?)";

                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                        pstmt.setInt(1, board_num);
                        pstmt.setInt(2, mem_num);

                        pstmt.executeUpdate();
                    }
                }

                sql = "update community c "
                    + "set like_count=(select count(*) from board_like l "
                    + "where l.board_num=c.board_num) "
                    + "where c.board_num=?";

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

                    pstmt.setInt(1, board_num);

                    pstmt.executeUpdate();
                }

                conn.commit();

                return deleted == 0 ? 1 : 0;

            } catch (Exception e) {

                conn.rollback();

                throw e;
            }

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


    public int insertReport(int board_num, int mem_num,
                            String reason, String content) {

        String sql = "insert into board_report "
            + "(report_num, board_num, mem_num, reason, content) "
            + "values(seq_board_report.nextval,?,?,?,?)";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);
            pstmt.setInt(2, mem_num);
            pstmt.setString(3, reason);
            pstmt.setString(4, content);

            return pstmt.executeUpdate();

        } catch (SQLException e) {

            if (e.getErrorCode() == 1) {
                return 0;
            }

            e.printStackTrace();

            return -1;

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


    public ArrayList<BoardCommentBean> getComments(int board_num) {

        ArrayList<BoardCommentBean> lists =
            new ArrayList<BoardCommentBean>();

        String sql = "select c.*, m.nickname "
            + "from board_comment c join members m "
            + "on c.mem_num=m.mem_num "
            + "where c.board_num=? "
            + "order by c.comment_num asc";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {

                    BoardCommentBean cb = new BoardCommentBean();

                    cb.setComment_num(rs.getInt("comment_num"));
                    cb.setBoard_num(rs.getInt("board_num"));
                    cb.setMem_num(rs.getInt("mem_num"));
                    cb.setNickname(rs.getString("nickname"));
                    cb.setContent(rs.getString("content"));
                    cb.setReg_date(rs.getDate("reg_date"));

                    lists.add(cb);
                }
            }

            return lists;

        } catch (Exception e) {

            throw new IllegalStateException("댓글 조회 실패", e);
        }
    }


    public int insertComment(int board_num, int mem_num, String content) {

        String sql = "insert into board_comment "
            + "(comment_num, board_num, mem_num, content) "
            + "values(seq_board_comment.nextval,?,?,?)";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, board_num);
            pstmt.setInt(2, mem_num);
            pstmt.setString(3, content);

            return pstmt.executeUpdate();

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


    public boolean isAdminCategory(String category) {

        return "review".equals(category)
            || "benchmark".equals(category)
            || "notice".equals(category);
    }


    public boolean isAdmin(int mem_num) {

        if (mem_num <= 0) {
            return false;
        }

        String sql = "select 1 from members "
            + "where mem_num=? and upper(role)='ADMIN'";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                return rs.next();
            }

        } catch (Exception e) {

            throw new IllegalStateException("관리자 권한 확인 실패", e);
        }
    }


    // 신고 목록 (관리자)
    public ArrayList<BoardReportBean> getReports(int mem_num) {

        ArrayList<BoardReportBean> lists =
            new ArrayList<BoardReportBean>();

        if (!isAdmin(mem_num)) {
            return lists;
        }

        String sql = "select r.*, m.nickname, c.title "
            + "from board_report r "
            + "join members m on r.mem_num=m.mem_num "
            + "join community c on r.board_num=c.board_num "
            + "order by r.report_num desc";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {

                BoardReportBean rb = new BoardReportBean();

                rb.setReport_num(rs.getInt("report_num"));
                rb.setBoard_num(rs.getInt("board_num"));
                rb.setMem_num(rs.getInt("mem_num"));
                rb.setNickname(rs.getString("nickname"));
                rb.setTitle(rs.getString("title"));
                rb.setReason(rs.getString("reason"));
                rb.setContent(rs.getString("content"));
                rb.setStatus(rs.getString("status"));
                rb.setReg_date(rs.getDate("reg_date"));

                lists.add(rb);
            }

            return lists;

        } catch (Exception e) {

            throw new IllegalStateException("신고 목록 조회 실패", e);
        }
    }


    // 신고 처리 상태 변경 (관리자)
    public int updateReportStatus(int report_num, int mem_num,
                                  String status) {

        if (!isAdmin(mem_num)) {
            return 0;
        }

        String sql = "update board_report "
            + "set status=? "
            + "where report_num=?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, status);
            pstmt.setInt(2, report_num);

            return pstmt.executeUpdate();

        } catch (Exception e) {

            e.printStackTrace();

            return -1;
        }
    }


}
