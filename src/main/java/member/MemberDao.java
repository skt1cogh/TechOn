package member;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;


public class MemberDao {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private MemberDao() {
		Context initContext;
		try {
			initContext = new InitialContext();
			Context envContext = (Context)initContext.lookup("java:comp/env"); // 다형성 이론
			DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
			System.out.println("연결");
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	private static MemberDao m;

	public static MemberDao getInstance() {
		if(m == null) {
			m = new MemberDao();
		}
		return m;
	}
	
	public int memberInsert(MemberBean mb) {
		int cnt = -1;
		
		
		return cnt;
	}
	
}
