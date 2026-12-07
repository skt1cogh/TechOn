package member;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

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
		
		String sql = "insert into members(mem_num , id , passwd, nickname, name, phone ,email, address) values(seq_members.nextval,?,?,?,?,?,?,?)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, mb.getId());
			pstmt.setString(2, mb.getPasswd());
			pstmt.setString(3, mb.getNickname());
			pstmt.setString(4, mb.getName());
			pstmt.setString(5, mb.getPhone());
			pstmt.setString(6, mb.getEmail());
			pstmt.setString(7, mb.getAddress());
			
			cnt = pstmt.executeUpdate();
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		
		return cnt;
	}
	
	public boolean selectMember(String check) {
		boolean flag = false;
		String sql = "select * from members where id = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, check);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				flag = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		
		return flag;
	}
	
	public boolean selectMemberNickname(String check) {
		boolean flag = false;
		String sql = "select * from members where nickname = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, check);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				flag = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		
		return flag;
	}
	
	public boolean selectMemberEmail(String check) {
		boolean flag = false;
		String sql = "select * from members where email = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, check);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				flag = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(rs != null) {
						rs.close();
					}
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		
		return flag;
	}
	
	public MemberBean memberIdFind(MemberBean bean) {
		MemberBean mb = new MemberBean();
		String sql = "select * from members where name = ? and email = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, bean.getName());
			pstmt.setString(2, bean.getEmail());
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				mb.setId(rs.getString("id"));
				mb.setName(rs.getString("name"));
				mb.setEmail(rs.getString("email"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(rs != null) {
						rs.close();
					}
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		return mb;
	}
	
	public MemberBean memberPwFind(MemberBean bean) {
		MemberBean mb = new MemberBean();
		String sql = "select * from members where id = ? and email = ? and name = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, bean.getId());
			pstmt.setString(2, bean.getEmail());
			pstmt.setString(3, bean.getName());
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				mb.setId(rs.getString("id"));
				mb.setName(rs.getString("name"));
				mb.setEmail(rs.getString("email"));
				mb.setPasswd(rs.getString("passwd"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(rs != null) {
						rs.close();
					}
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		return mb;
	}
	
	public MemberBean memberLogin(MemberBean bean) {
		MemberBean mb = new MemberBean();
		String sql = "select * from members where id = ? and passwd = ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, bean.getId());
			pstmt.setString(2, bean.getPasswd());
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				mb.setMem_num(rs.getInt("mem_num"));
				mb.setId(rs.getString("id"));
				mb.setPasswd(rs.getString("passwd"));
				mb.setNickname(rs.getString("Nickname"));
				mb.setName(rs.getString("name"));
				mb.setPhone(rs.getString("phone"));
				mb.setEmail(rs.getString("email"));
				mb.setAddress(rs.getString("address"));
				mb.setRole(rs.getString("address"));
				mb.setJoin_date(String.valueOf(rs.getDate("join_date")));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(rs != null) {
						rs.close();
					}
					if(pstmt != null) {
					pstmt.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		return mb;
	}
}
