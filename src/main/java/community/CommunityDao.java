package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class CommunityDao {

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    private static CommunityDao dao;

    public static CommunityDao getInstance() {
        if (dao == null) {
            dao = new CommunityDao();
        }
        return dao;
    }

    private CommunityDao() {
    }

    private Connection getConnection() {
        try {
            Context initContext = new InitialContext();
            Context envContext = (Context)initContext.lookup("java:comp/env");
            DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");

            conn = ds.getConnection();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return conn;
    }

    public int insertArticle(CommunityBean cb) {

        int cnt = -1;

        conn = getConnection();

        String sql = "insert into community "
                + "(board_num, mem_num, category, est_num, title, content, "
                + "view_count, like_count, reg_date, image) "
                + "values(community_seq.nextval,?,?,?,?,?,0,0,sysdate,?)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, cb.getMem_num());
            pstmt.setString(2, cb.getCategory());
            pstmt.setObject(3, cb.getEst_num());
            pstmt.setString(4, cb.getTitle());
            pstmt.setString(5, cb.getContent());
            pstmt.setString(6, cb.getImage());

            cnt = pstmt.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();

            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return cnt;
    }

    public ArrayList<CommunityBean> getArticles(String category) {

        ArrayList<CommunityBean> lists = new ArrayList<CommunityBean>();

        conn = getConnection();

        String sql = "select * from community where category=? "
                + "order by board_num desc";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, category);

            rs = pstmt.executeQuery();

            while (rs.next()) {

                CommunityBean cb = new CommunityBean();

                cb.setBoard_num(rs.getInt("board_num"));
                cb.setMem_num(rs.getInt("mem_num"));
                cb.setCategory(rs.getString("category"));
                cb.setEst_num((Integer)rs.getObject("est_num", Integer.class));
                cb.setTitle(rs.getString("title"));
                cb.setContent(rs.getString("content"));
                cb.setView_count(rs.getInt("view_count"));
                cb.setLike_count(rs.getInt("like_count"));
                cb.setReg_date(rs.getDate("reg_date"));
                cb.setImage(rs.getString("image"));

                lists.add(cb);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();

            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return lists;
    }
}