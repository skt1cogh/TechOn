package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import community.CommunityBean;

public class MyPageDao {

    private static final MyPageDao dao = new MyPageDao();

    public static MyPageDao getInstance() {

        return dao;
    }

    private MyPageDao() {

    }


    private Connection getConnection() throws Exception {

        Context initContext = new InitialContext();

        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        DataSource ds =
            (DataSource)envContext.lookup("jdbc/OracleDB");

        return ds.getConnection();
    }


    // 나의 견적 개수

    public int getEstimateCount(int mem_num) {

        String sql = "select count(*) from estimate "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 나의 수리 신청 개수

    public int getRepairCount(int mem_num) {

        String sql = "select count(*) from repair "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 나의 대여 신청 개수

    public int getRentalCount(int mem_num) {

        String sql = "select count(*) from rental "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 내가 작성한 게시글 개수 (문의 제외)

    public int getBoardCount(int mem_num) {

        String sql = "select count(*) from community "
                   + "where mem_num=? and category<>'inquiry'";

        return getCount(sql, mem_num);
    }


    // 내가 작성한 댓글 개수

    public int getCommentCount(int mem_num) {

        String sql = "select count(*) from board_comment "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 내가 좋아요한 게시글 개수

    public int getLikeCount(int mem_num) {

        String sql = "select count(*) from board_like "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 내가 작성한 문의글 개수

    public int getInquiryCount(int mem_num) {

        String sql = "select count(*) from community "
                   + "where mem_num=? and category='inquiry'";

        return getCount(sql, mem_num);
    }


    // 내가 신고한 게시글 개수

    public int getReportCount(int mem_num) {

        String sql = "select count(*) from board_report "
                   + "where mem_num=?";

        return getCount(sql, mem_num);
    }


    // 개수 조회 공통 메서드

    private int getCount(String sql, int mem_num) {

        int count = 0;

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                if(rs.next()){

                    count = rs.getInt(1);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException("이용 내역 조회 실패", e);
        }

        return count;
    }


    // 최근 작성한 게시글 5개 조회

    public ArrayList<CommunityBean> getMyBoards(int mem_num) {

        ArrayList<CommunityBean> lists =
            new ArrayList<CommunityBean>();

        String sql = "select * from ( "
                   + "select * from community "
                   + "where mem_num=? "
                   + "and category<>'inquiry' "
                   + "order by reg_date desc, board_num desc "
                   + ") where rownum <= 5";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                while(rs.next()){

                    CommunityBean cb = new CommunityBean();

                    cb.setBoard_num(rs.getInt("board_num"));
                    cb.setMem_num(rs.getInt("mem_num"));
                    cb.setCategory(rs.getString("category"));

                    int est_num = rs.getInt("est_num");

                    cb.setEst_num(rs.wasNull()
                        ? null : Integer.valueOf(est_num));

                    cb.setTitle(rs.getString("title"));
                    cb.setContent(rs.getString("content"));
                    cb.setView_count(rs.getInt("view_count"));
                    cb.setLike_count(rs.getInt("like_count"));
                    cb.setReg_date(rs.getDate("reg_date"));

                    lists.add(cb);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException("게시글 조회 실패", e);
        }

        return lists;
    }


    // 최근 작성한 문의글 5개 조회

    public ArrayList<CommunityBean> getMyInquiries(int mem_num) {

        ArrayList<CommunityBean> lists =
            new ArrayList<CommunityBean>();

        String sql = "select * from ( "
                   + "select * from community "
                   + "where mem_num=? "
                   + "and category='inquiry' "
                   + "order by reg_date desc, board_num desc "
                   + ") where rownum <= 5";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, mem_num);

            try (ResultSet rs = pstmt.executeQuery()) {

                while(rs.next()){

                    CommunityBean cb = new CommunityBean();

                    cb.setBoard_num(rs.getInt("board_num"));
                    cb.setMem_num(rs.getInt("mem_num"));
                    cb.setCategory(rs.getString("category"));
                    cb.setTitle(rs.getString("title"));
                    cb.setContent(rs.getString("content"));
                    cb.setView_count(rs.getInt("view_count"));
                    cb.setLike_count(rs.getInt("like_count"));
                    cb.setReg_date(rs.getDate("reg_date"));

                    lists.add(cb);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException("문의글 조회 실패", e);
        }

        return lists;
    }

}