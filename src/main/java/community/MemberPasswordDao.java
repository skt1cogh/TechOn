package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.nio.charset.StandardCharsets;
import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class MemberPasswordDao {

    private static final MemberPasswordDao dao = new MemberPasswordDao();

    private MemberPasswordDao() {}

    public static MemberPasswordDao getInstance() {
        return dao;
    }

    private Connection getConnection() throws Exception {
        Context initContext = new InitialContext();
        Context envContext = (Context)initContext.lookup("java:comp/env");
        DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
        return ds.getConnection();
    }

    public static boolean validPassword(String value) {
        return value != null && !value.trim().isEmpty()
            && value.getBytes(StandardCharsets.UTF_8).length <= 100;
    }

    public int updatePassword(int mem_num, String old_passwd,
                              String new_passwd) {

        if(mem_num <= 0 || !validPassword(old_passwd)
            || !validPassword(new_passwd)
            || new_passwd.length() < 4
            || old_passwd.equals(new_passwd)) {
            return -1;
        }

        // 기존 로그인 방식과 동일한 passwd 컬럼을 사용한다.
        // 현재 비밀번호 검사와 변경을 하나의 SQL로 처리한다.
        String sql = "update members set passwd=? "
                   + "where mem_num=? and passwd=?";

        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, new_passwd);
                pstmt.setInt(2, mem_num);
                pstmt.setString(3, old_passwd);
                int cnt = pstmt.executeUpdate();
                if(cnt == 1){
                    conn.commit();
                    return 1;
                }
                conn.rollback();
                return cnt == 0 ? 0 : -1;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            // 비밀번호나 SQL 파라미터를 로그에 남기지 않는다.
            System.err.println("비밀번호 변경 처리 실패: " + e.getClass().getSimpleName());
            return -1;
        }
    }
}
