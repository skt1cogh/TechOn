package repair;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import rental.RentalBean;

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
	
	public int countRental(String[] statuses, String deviceType, String keyword) {
		int count = 0;

		ArrayList<String> params = new ArrayList<String>();
		String sql = "select count(*) from rental rn "
				   + "join rental_product rp on rn.rental_prod_num = rp.rental_prod_num "
				   + "where 1=1 ";

		if(statuses != null && statuses.length > 0) {
			sql += "and rn.rental_status in (";
			for(int i = 0; i < statuses.length; i++) {
				sql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			sql += ") ";
		}

		if(deviceType != null && !deviceType.equals("") && !deviceType.equals("all")) {
			sql += "and rp.category_code = ? ";
			params.add(deviceType);
		}

		if(keyword != null && !keyword.equals("")) {
			sql += "and (lower(rp.model_name) like lower(?) or lower(rn.rental_note) like lower(?) or to_char(rn.rental_num) like ?) ";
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
		return count;
	}

	// 2. 대여 페이징 목록 조회
	public ArrayList<RentalBean> selectRentalPaging(int startRow, int endRow, String[] statuses, String deviceType, String keyword) {
		ArrayList<RentalBean> list = new ArrayList<RentalBean>();
		ArrayList<String> params = new ArrayList<String>();

		String innerSql = "select rn.* from rental rn "
						+ "join rental_product rp on rn.rental_prod_num = rp.rental_prod_num "
						+ "where 1=1 ";

		if(statuses != null && statuses.length > 0) {
			innerSql += "and rn.rental_status in (";
			for(int i = 0; i < statuses.length; i++) {
				innerSql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			innerSql += ") ";
		}

		if(deviceType != null && !deviceType.equals("") && !deviceType.equals("all")) {
			innerSql += "and rp.category_code = ? ";
			params.add(deviceType);
		}

		if(keyword != null && !keyword.equals("")) {
			innerSql += "and (lower(rp.model_name) like lower(?) or lower(rn.rental_note) like lower(?) or to_char(rn.rental_num) like ?) ";
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
			params.add("%" + keyword + "%");
		}

		innerSql += "order by rn.rental_num desc";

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
				RentalBean rnb = new RentalBean();
				rnb.setRental_num(rs.getInt("rental_num"));
				rnb.setMem_num(rs.getInt("mem_num"));
				rnb.setRental_prod_num(rs.getInt("rental_prod_num"));
				rnb.setRental_note(rs.getString("rental_note"));
				rnb.setRental_cost(rs.getInt("rental_cost"));
				rnb.setRental_method(rs.getString("rental_method"));
				rnb.setRental_status(rs.getString("rental_status"));
				rnb.setStart_date(rs.getDate("start_date") != null ? rs.getDate("start_date").toString() : "-");
				rnb.setEnd_date(rs.getDate("end_date") != null ? rs.getDate("end_date").toString() : "-");
				rnb.setReg_date(rs.getDate("reg_date") != null ? rs.getDate("reg_date").toString() : "-");
				list.add(rnb);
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
}
