package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class MyActivityDao {

    private static final MyActivityDao dao = new MyActivityDao();

    private MyActivityDao() {
    }

    public static MyActivityDao getInstance() {
        return dao;
    }

    private Connection getConnection() throws Exception {
        Context initContext = new InitialContext();
        Context envContext = (Context)initContext.lookup("java:comp/env");
        DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
        return ds.getConnection();
    }

    // 공통 게시글 정보 및 실제 좋아요 수
    private static final String BOARD_COLUMNS =
        "c.board_num, c.category, c.title, c.board_status, "
        + "m.nickname, nvl(c.view_count,0) view_count, "
        + "(select count(*) from board_like bl "
        + "where bl.board_num=c.board_num) like_count, ";

    // 내가 작성한 게시글 (문의는 별도 메뉴에서 확인)
    public ArrayList<MyActivityBean> getMyBoards(int mem_num) {
        String sql = "select " + BOARD_COLUMNS
            + "c.board_num activity_num, c.reg_date "
            + "from community c join members m on c.mem_num=m.mem_num "
            + "where c.mem_num=? and c.category<>'inquiry' "
            + "and c.board_status='정상' order by c.board_num desc";
        return getActivities(mem_num, sql, "board");
    }

    // 내가 작성한 댓글
    public ArrayList<MyActivityBean> getMyComments(int mem_num) {
        String sql = "select " + BOARD_COLUMNS
            + "b.comment_num activity_num, b.content activity_content, b.reg_date "
            + "from board_comment b join community c on b.board_num=c.board_num "
            + "join members m on c.mem_num=m.mem_num "
            + "where b.mem_num=? and c.board_status='정상' "
            + "order by b.comment_num desc";
        return getActivities(mem_num, sql, "comment");
    }

    // 좋아요한 게시글
    public ArrayList<MyActivityBean> getMyLikes(int mem_num) {
        String sql = "select " + BOARD_COLUMNS
            + "l.like_num activity_num, l.reg_date "
            + "from board_like l join community c on l.board_num=c.board_num "
            + "join members m on c.mem_num=m.mem_num "
            + "where l.mem_num=? and c.board_status='정상' "
            + "order by l.like_num desc";
        return getActivities(mem_num, sql, "like");
    }

    // 나의 문의 내역
    public ArrayList<MyActivityBean> getMyInquiries(int mem_num) {
        String sql = "select " + BOARD_COLUMNS
            + "c.board_num activity_num, c.reg_date "
            + "from community c join members m on c.mem_num=m.mem_num "
            + "where c.mem_num=? and c.category='inquiry' "
            + "and c.board_status='정상' order by c.board_num desc";
        return getActivities(mem_num, sql, "inquiry");
    }

    // 나의 신고 내역: 차단/삭제 후에도 신고 기록 유지
    public ArrayList<MyActivityBean> getMyReports(int mem_num) {
        String sql = "select " + BOARD_COLUMNS
            + "r.report_num activity_num, r.content activity_content, "
            + "r.reason, r.reg_date, "
            + "case when c.board_status in ('차단','삭제') "
            + "then c.board_status else r.status end display_status "
            + "from board_report r join community c on r.board_num=c.board_num "
            + "join members m on c.mem_num=m.mem_num "
            + "where r.mem_num=? order by r.report_num desc";
        return getActivities(mem_num, sql, "report");
    }

    private ArrayList<MyActivityBean> getActivities(
            int mem_num, String sql, String kind) {

        ArrayList<MyActivityBean> lists = new ArrayList<MyActivityBean>();

        if (mem_num <= 0) {
            return lists;
        }

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    MyActivityBean mb = new MyActivityBean();

                    mb.setNum(rs.getInt("activity_num"));
                    mb.setBoard_num(rs.getInt("board_num"));
                    mb.setCategory(rs.getString("category"));
                    mb.setTitle(rs.getString("title"));
                    mb.setNickname(rs.getString("nickname"));
                    mb.setBoard_status(rs.getString("board_status"));
                    mb.setView_count(rs.getInt("view_count"));
                    mb.setLike_count(rs.getInt("like_count"));
                    mb.setReg_date(rs.getDate("reg_date"));

                    if ("comment".equals(kind) || "report".equals(kind)) {
                        mb.setContent(rs.getString("activity_content"));
                    }

                    if ("report".equals(kind)) {
                        mb.setReason(rs.getString("reason"));
                        mb.setStatus(rs.getString("display_status"));
                    }

                    lists.add(mb);
                }
            }

            return lists;

        } catch (Exception e) {
            throw new IllegalStateException("커뮤니티 활동 조회 실패: " + kind, e);
        }
    }
}
