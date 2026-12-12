package repair;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class RepairDao {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private RepairDao() {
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

	private static RepairDao m;

	public static RepairDao getInstance() {
		if(m == null) {
			m = new RepairDao();
		}
		return m;
	}

	// 1. 수리 목록 개수 조회 (필터 적용)
	public int countRepair(String[] statuses, String deviceType, String keyword) {
		int count = 0;
		ArrayList<String> params = new ArrayList<String>();
		String sql = "select count(*) from repair where 1=1 ";

		if(statuses != null && statuses.length > 0) {
			sql += "and repair_status in (";
			for(int i = 0; i < statuses.length; i++) {
				sql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			sql += ") ";
		}

		if(deviceType != null && !deviceType.equals("") && !deviceType.equals("all")) {
			sql += "and repair_category = ? ";
			params.add(deviceType);
		}

		if(keyword != null && !keyword.equals("")) {
			sql += "and (lower(model_name) like lower(?) or lower(symptom) like lower(?) or to_char(repair_num) like ?) ";
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
		}

		try {
			pstmt = conn.prepareStatement(sql);
			for(int i = 0; i < params.size(); i++) {
				pstmt.setString(i + 1, params.get(i));
			}
			rs = pstmt.executeQuery();
			if(rs.next()) {
				count = rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null) rs.close();
				if(pstmt != null) pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return count;
	}

	// 2. 수리 페이징 목록 조회
	public ArrayList<RepairBean> selectRepairPaging(int startRow, int endRow, String[] statuses, String deviceType, String keyword) {
		ArrayList<RepairBean> list = new ArrayList<RepairBean>();
		ArrayList<String> params = new ArrayList<String>();
		String innerSql = "select * from repair where 1=1 ";

		if(statuses != null && statuses.length > 0) {
			innerSql += "and repair_status in (";
			for(int i = 0; i < statuses.length; i++) {
				innerSql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			innerSql += ") ";
		}

		if(deviceType != null && !deviceType.equals("") && !deviceType.equals("all")) {
			innerSql += "and repair_category = ? ";
			params.add(deviceType);
		}

		if(keyword != null && !keyword.equals("")) {
			innerSql += "and (lower(model_name) like lower(?) or lower(symptom) like lower(?) or to_char(repair_num) like ?) ";
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
		}

		innerSql += "order by repair_num desc";

		String sql = "select * from ( "
				   + "select rownum as rnum, a.* from (" + innerSql + ") a "
				   + "where rownum <= ? "
				   + ") where rnum >= ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = 1;
			for(int i = 0; i < params.size(); i++) {
				pstmt.setString(idx++, params.get(i));
			}
			pstmt.setInt(idx++, endRow);
			pstmt.setInt(idx, startRow);

			rs = pstmt.executeQuery();
			while(rs.next()) {
				RepairBean rb = new RepairBean();
				rb.setRepair_num(rs.getInt("repair_num"));
				rb.setMem_num(rs.getInt("mem_num"));
				rb.setRepair_category(rs.getString("repair_category"));
				rb.setModel_name(rs.getString("model_name"));
				rb.setSymptom(rs.getString("symptom"));
				rb.setRepair_method(rs.getString("repair_method"));
				rb.setRepair_cost(rs.getInt("repair_cost"));
				rb.setDiagnosis(rs.getString("diagnosis"));
				rb.setRepair_status(rs.getString("repair_status"));
				rb.setReg_date(rs.getDate("reg_date") != null ? rs.getDate("reg_date").toString() : "-");
				list.add(rb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null) rs.close();
				if(pstmt != null) pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}

	public int insertRepair(RepairBean rb) {
		int cnt = -1;
		String sql = "insert into repair(repair_num, mem_num, repair_category, model_name, symptom, repair_method, repair_status, reg_date) "
				+ "values(seq_repair.nextval,?,?,?,?,?,'접수대기',sysdate)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rb.getMem_num());
			pstmt.setString(2, rb.getRepair_category());
			pstmt.setString(3, rb.getModel_name());
			pstmt.setString(4, rb.getSymptom());
			pstmt.setString(5, rb.getRepair_method());

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}//insertRepair

	public ArrayList<RepairBean> getRepairList(int mem_num) {
		ArrayList<RepairBean> lists = new ArrayList<RepairBean>();
		String sql = "select repair_num, mem_num, repair_category, model_name, symptom, repair_method, repair_cost, diagnosis, repair_status, "
				+ "to_char(reg_date,'YYYY-MM-DD') as reg_date from repair where mem_num=? order by repair_num desc";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				RepairBean rb = makeRepairBean(rs);
				lists.add(rb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}//getRepairList

	public RepairBean selectByRepairNum(int repair_num) {
		RepairBean rb = null;
		String sql = "select repair_num, mem_num, repair_category, model_name, symptom, repair_method, repair_cost, diagnosis, repair_status, "
				+ "to_char(reg_date,'YYYY-MM-DD') as reg_date from repair where repair_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, repair_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				rb = makeRepairBean(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return rb;
	}//selectByRepairNum

	public int cancelRepair(int repair_num, int mem_num) {
		int cnt = -1;
		String sql = "update repair set repair_status='취소' where repair_num=? and mem_num=? and repair_status='접수대기'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, repair_num);
			pstmt.setInt(2, mem_num);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}//cancelRepair

	public int updateSymptom(int repair_num, int mem_num, String symptom) {
		int cnt = -1;
		String sql = "update repair set symptom=? "
				+ "where repair_num=? and mem_num=? and repair_status='접수대기'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, symptom);
			pstmt.setInt(2, repair_num);
			pstmt.setInt(3, mem_num);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}//updateSymptom

	// 수리 결제 완료 처리
	public int payRepair(int repair_num, int mem_num) {
		int cnt = -1;
		String sql = "update repair set repair_status='결제 완료' "
				+ "where repair_num=? and mem_num=? and repair_status='진단완료' and repair_cost > 0";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, repair_num);
			pstmt.setInt(2, mem_num);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}//payRepair

	public RepairBean makeRepairBean(ResultSet rs) throws SQLException {
		RepairBean rb = new RepairBean();
		rb.setRepair_num(rs.getInt("repair_num"));
		rb.setMem_num(rs.getInt("mem_num"));
		rb.setRepair_category(rs.getString("repair_category"));
		rb.setModel_name(rs.getString("model_name"));
		rb.setSymptom(rs.getString("symptom"));
		rb.setRepair_method(rs.getString("repair_method"));
		rb.setRepair_cost(rs.getInt("repair_cost"));
		rb.setDiagnosis(rs.getString("diagnosis"));
		rb.setRepair_status(rs.getString("repair_status"));
		rb.setReg_date(rs.getString("reg_date"));
		return rb;
	}//makeRepairBean

	// 1. 수리 단건 조회
	public RepairBean selectRepairByNum(int repair_num) {
	    RepairBean rb = null;
	    String sql = "select * from repair where repair_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, repair_num);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            rb = new RepairBean();
	            rb.setRepair_num(rs.getInt("repair_num"));
	            rb.setMem_num(rs.getInt("mem_num"));
	            rb.setRepair_category(rs.getString("repair_category"));
	            rb.setModel_name(rs.getString("model_name"));
	            rb.setSymptom(rs.getString("symptom"));
	            rb.setRepair_method(rs.getString("repair_method"));
	            rb.setRepair_cost(rs.getInt("repair_cost"));
	            rb.setDiagnosis(rs.getString("diagnosis"));
	            rb.setRepair_status(rs.getString("repair_status"));
	            rb.setReg_date(String.valueOf(rs.getDate("reg_date")));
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
	    return rb;
	}

	// 2. 관리자 수리 상태 / 수리비 / 진단 답변 저장
	public int updateRepairAdmin(int repair_num, String repair_status, int repair_cost, String diagnosis) {
	    int cnt = 0;
	    String sql = "update repair set repair_status = ?, repair_cost = ?, diagnosis = ? where repair_num = ?";

	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setString(1, repair_status);
	        pstmt.setInt(2, repair_cost);
	        pstmt.setString(3, diagnosis);
	        pstmt.setInt(4, repair_num);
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