package member;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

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
				mb.setRole(rs.getString("role"));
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
	
	// 1. 조건별 회원 수 조회
	public int countMember(String[] roles, String searchType, String keyword) {
	    int count = 0;
	    ArrayList<String> params = new ArrayList<String>();
	    String sql = "select count(*) from members where 1=1 ";

	    if (roles != null && roles.length > 0) {
	        sql += "and upper(role) in (";
	        for (int i = 0; i < roles.length; i++) {
	            sql += (i == 0) ? "upper(?)" : ", upper(?)";
	            params.add(roles[i]);
	        }
	        sql += ") ";
	    }

	    if (keyword != null && !keyword.isEmpty()) {
	        if ("id".equals(searchType)) {
	            sql += "and lower(id) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("name".equals(searchType)) {
	            sql += "and lower(name) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("nickname".equals(searchType)) {
	            sql += "and lower(nickname) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("phone".equals(searchType)) {
	            sql += "and phone like ? ";
	            params.add("%" + keyword + "%");
	        } else if ("email".equals(searchType)) {
	            sql += "and lower(email) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else {
	            sql += "and (lower(id) like lower(?) or lower(name) like lower(?) or lower(nickname) like lower(?) "
	                 + "or phone like ? or lower(email) like lower(?) or to_char(mem_num) like ?) ";
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	        }
	    }

	    try {
	        pstmt = conn.prepareStatement(sql);
	        for (int i = 0; i < params.size(); i++) {
	            pstmt.setString(i + 1, params.get(i));
	        }
	        rs = pstmt.executeQuery();
	        if (rs.next()) {
	            count = rs.getInt(1);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if (rs != null) rs.close();
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return count;
	}

	// 2. 조건별 회원 페이징 목록 조회
	public ArrayList<MemberBean> selectMemberPaging(int startRow, int endRow, String[] roles, String searchType, String keyword, String sort) {
	    ArrayList<MemberBean> list = new ArrayList<MemberBean>();
	    ArrayList<String> params = new ArrayList<String>();
	    String innerSql = "select * from members where 1=1 ";

	    if (roles != null && roles.length > 0) {
	        innerSql += "and upper(role) in (";
	        for (int i = 0; i < roles.length; i++) {
	            innerSql += (i == 0) ? "upper(?)" : ", upper(?)";
	            params.add(roles[i]);
	        }
	        innerSql += ") ";
	    }

	    if (keyword != null && !keyword.isEmpty()) {
	        if ("id".equals(searchType)) {
	            innerSql += "and lower(id) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("name".equals(searchType)) {
	            innerSql += "and lower(name) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("nickname".equals(searchType)) {
	            innerSql += "and lower(nickname) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else if ("phone".equals(searchType)) {
	            innerSql += "and phone like ? ";
	            params.add("%" + keyword + "%");
	        } else if ("email".equals(searchType)) {
	            innerSql += "and lower(email) like lower(?) ";
	            params.add("%" + keyword + "%");
	        } else {
	            innerSql += "and (lower(id) like lower(?) or lower(name) like lower(?) or lower(nickname) like lower(?) "
	                      + "or phone like ? or lower(email) like lower(?) or to_char(mem_num) like ?) ";
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	            params.add("%" + keyword + "%");
	        }
	    }

	    if ("oldest".equals(sort)) {
	        innerSql += "order by join_date asc, mem_num asc";
	    } else if ("name".equals(sort)) {
	        innerSql += "order by name asc, mem_num desc";
	    } else {
	        innerSql += "order by join_date desc, mem_num desc";
	    }

	    String sql = "select * from ( "
	               + "select rownum as rnum, a.* from (" + innerSql + ") a "
	               + "where rownum <= ? "
	               + ") where rnum >= ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        int idx = 1;
	        for (int i = 0; i < params.size(); i++) {
	            pstmt.setString(idx++, params.get(i));
	        }
	        pstmt.setInt(idx++, endRow);
	        pstmt.setInt(idx, startRow);

	        rs = pstmt.executeQuery();
	        while (rs.next()) {
	            MemberBean mb = new MemberBean();
	            mb.setMem_num(rs.getInt("mem_num"));
	            mb.setId(rs.getString("id"));
	            mb.setNickname(rs.getString("nickname"));
	            mb.setName(rs.getString("name"));
	            mb.setPhone(rs.getString("phone"));
	            mb.setEmail(rs.getString("email"));
	            mb.setAddress(rs.getString("address"));
	            mb.setRole(rs.getString("role"));
	            mb.setJoin_date(rs.getDate("join_date") != null ? rs.getDate("join_date").toString() : "-");
	            list.add(mb);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if (rs != null) rs.close();
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return list;
	}
	
	public MemberBean selectMemberByNum(int mem_num) {
	    MemberBean mb = null;
	    String sql = "select * from members where mem_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, mem_num);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            mb = new MemberBean();
	            mb.setMem_num(rs.getInt("mem_num"));
	            mb.setId(rs.getString("id"));
	            mb.setNickname(rs.getString("nickname"));
	            mb.setName(rs.getString("name"));
	            mb.setPhone(rs.getString("phone"));
	            mb.setEmail(rs.getString("email"));
	            mb.setAddress(rs.getString("address"));
	            mb.setRole(rs.getString("role"));
	            mb.setJoin_date(rs.getDate("join_date") != null ? rs.getDate("join_date").toString() : "-");
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if (rs != null) rs.close();
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return mb;
	}

	public int updateMemberRole(int mem_num, String role) {
	    int cnt = 0;
	    String sql = "update members set role = ? where mem_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setString(1, role);
	        pstmt.setInt(2, mem_num);
	        cnt = pstmt.executeUpdate();
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return cnt;
	}

	public int deleteMember(int mem_num) {
	    int cnt = 0;
	    String sql = "delete from members where mem_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, mem_num);
	        cnt = pstmt.executeUpdate();
	    } catch (SQLException e) {
	        if (e.getErrorCode() == 2292) {
	            cnt = -2; // 주문/대여/수리/게시글 등 자식 레코드 존재
	        } else {
	            e.printStackTrace();
	            cnt = -1;
	        }
	    } finally {
	        try {
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return cnt;
	}
	
	public int withdrawMember(int mem_num) {
	    int cnt = 0;
	    String sql = "update members set role = 'OUT' where mem_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, mem_num);
	        cnt = pstmt.executeUpdate();
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if (pstmt != null) pstmt.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }
	    return cnt;
	}
}
