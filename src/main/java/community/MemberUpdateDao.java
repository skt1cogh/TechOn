package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import member.MemberBean;

public class MemberUpdateDao {

    private static final MemberUpdateDao dao =
        new MemberUpdateDao();

    private MemberUpdateDao() {
    }

    public static MemberUpdateDao getInstance() {

        return dao;
    }

    // DB 연결
    private Connection getConnection() throws Exception {

        Context initContext = new InitialContext();

        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        DataSource ds =
            (DataSource)envContext.lookup("jdbc/OracleDB");

        return ds.getConnection();
    }

    // 현재 회원정보 조회
    public MemberBean getMemberInfo(int mem_num) {

        MemberBean mb = null;

        String sql = "select mem_num, id, nickname, "
                   + "name, phone, email, address "
                   + "from members where mem_num=?";

        try(Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql)){

            pstmt.setInt(1, mem_num);

            try(ResultSet rs = pstmt.executeQuery()){

                if(rs.next()){

                    mb = new MemberBean();

                    mb.setMem_num(rs.getInt("mem_num"));
                    mb.setId(rs.getString("id"));
                    mb.setNickname(rs.getString("nickname"));
                    mb.setName(rs.getString("name"));
                    mb.setPhone(rs.getString("phone"));
                    mb.setEmail(rs.getString("email"));
                    mb.setAddress(rs.getString("address"));
                }
            }

        }catch(Exception e){

            throw new IllegalStateException(
                "회원정보 조회 실패", e);
        }

        return mb;
    }

    // 회원정보 수정
    public int updateMember(MemberBean mb) {

        int cnt = -1;

        String sql = "update members "
                   + "set nickname=?, name=?, phone=?, "
                   + "email=?, address=? "
                   + "where mem_num=?";

        try(Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql)){

            pstmt.setString(1, mb.getNickname());
            pstmt.setString(2, mb.getName());
            pstmt.setString(3, mb.getPhone());
            pstmt.setString(4, mb.getEmail());
            pstmt.setString(5, mb.getAddress());
            pstmt.setInt(6, mb.getMem_num());

            cnt = pstmt.executeUpdate();

        }catch(Exception e){

            e.printStackTrace();
        }

        return cnt;
    }
}