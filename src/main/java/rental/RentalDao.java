package rental;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import com.oreilly.servlet.MultipartRequest;

import member.MemberBean;

public class RentalDao { 

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static RentalDao rdao;
	Context initContext;

	public static RentalDao getInstance() {
		if(rdao == null) {
			rdao = new RentalDao();
		}
		return rdao;
	}//getInstance

	private RentalDao() {
		try {
			initContext = new InitialContext();
			Context envContext = (Context) initContext.lookup("java:comp/env");
			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();

		} catch (Exception e) {
			e.printStackTrace();
		}
	}//RentalDao

	public MemberBean getMember(int mem_num) {
		MemberBean mb = null;
		String sql = "select * from members where mem_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				mb = new MemberBean();
				mb.setMem_num(rs.getInt("mem_num"));
				mb.setId(rs.getString("id"));
				mb.setName(rs.getString("name"));
				mb.setNickname(rs.getString("nickname"));
				mb.setPhone(rs.getString("phone"));
				mb.setEmail(rs.getString("email"));
				mb.setAddress(rs.getString("address"));
				mb.setRole(rs.getString("role"));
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
		return mb;
	}//getMember

	public ArrayList<RentalBean> productAll() {
		ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
		String sql = "select * from rental_product order by category_code, rental_prod_num";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				RentalBean pb = makeProductBean(rs);
				lists.add(pb);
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
	}//productAll

	public ArrayList<RentalBean> productSearch(String category_code, String price, String keyword, String sort) {
		ArrayList<RentalBean> lists = new ArrayList<RentalBean>();

		String sql = "select * from rental_product ";
		sql += "where category_code like ? and model_name like ? ";
		sql += "and day_price between ? and ? ";

		if(sort.equals("cheap")) {
			sql += "order by day_price asc";
		}else if(sort.equals("expensive")) {
			sql += "order by day_price desc";
		}else {
			sql += "order by rental_prod_num desc";
		}

		int min = 0;
		int max = 999999999;
		if(price.equals("1")) {
			max = 9999;
		}else if(price.equals("2")) {
			min = 10000;
			max = 19999;
		}else if(price.equals("3")) {
			min = 20000;
		}

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, category_code + "%");
			pstmt.setString(2, "%" + keyword + "%");
			pstmt.setInt(3, min);
			pstmt.setInt(4, max);

			rs = pstmt.executeQuery();
			while(rs.next()) {
				RentalBean pb = makeProductBean(rs);
				lists.add(pb);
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
	}//productSearch

	public RentalBean selectByProdNum(int rental_prod_num) {
		RentalBean pb = null;
		String sql = "select * from rental_product where rental_prod_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_prod_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				pb = makeProductBean(rs);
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
		return pb;
	}//selectByProdNum

	public boolean isRenting(int rental_prod_num) {
		boolean renting = false;
		String sql = "select count(*) as cnt from rental "
				+ "where rental_prod_num=? and rental_status in ('신청완료', '결제 완료', '대여중')";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_prod_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				if(rs.getInt("cnt") > 0) {
					renting = true;
				}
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
		return renting;
	}//isRenting

	public int getNextProdNum() {
		int num = -1;
		String sql = "select seq_rental_product.nextval as num from dual";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				num = rs.getInt("num");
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
		return num;
	}//getNextProdNum

	public int insertProduct(MultipartRequest mr) {
		int cnt = -1;
		String sql = "insert into rental_product(rental_prod_num, category_code, model_name, day_price, rental_img, rental_detail) "
				   + "values(seq_rental_product.nextval,?,?,?,?,?)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, mr.getParameter("category_code"));
			pstmt.setString(2, mr.getParameter("model_name"));
			pstmt.setInt(3, Integer.parseInt(mr.getParameter("day_price")));
			pstmt.setString(4, mr.getFilesystemName("rental_img"));
			pstmt.setString(5, mr.getParameter("rental_detail"));

			cnt = pstmt.executeUpdate();

		} catch (Exception e) {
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
	}//insertProduct

	public int updateProduct(MultipartRequest mr) {
		int cnt = -1;
		String sql = "update rental_product set category_code=?, model_name=?, day_price=? where rental_prod_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, mr.getParameter("category_code"));
			pstmt.setString(2, mr.getParameter("model_name"));
			pstmt.setInt(3, Integer.parseInt(mr.getParameter("day_price")));
			pstmt.setInt(4, Integer.parseInt(mr.getParameter("rental_prod_num")));

			cnt = pstmt.executeUpdate();

		} catch (Exception e) {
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
	}//updateProduct

	public int updateProduct(MultipartRequest mr, String img) {
		int cnt = -1;
		String sql = "update rental_product set category_code=?, model_name=?, day_price=?, rental_img=?, rental_detail=? where rental_prod_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, mr.getParameter("category_code"));
			pstmt.setString(2, mr.getParameter("model_name"));
			pstmt.setInt(3, Integer.parseInt(mr.getParameter("day_price")));
			pstmt.setString(4, img);
			pstmt.setString(5, mr.getParameter("rental_detail"));
			pstmt.setInt(6, Integer.parseInt(mr.getParameter("rental_prod_num")));

			cnt = pstmt.executeUpdate();

		} catch (Exception e) {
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
	}//updateProduct(mr, img)

	public int deleteProduct(int rental_prod_num) {
		int cnt = -1;
		String sql = "delete from rental_product where rental_prod_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_prod_num);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			// 대여 신청(RENTAL)이 이 상품을 참조하고 있으면 지울 수 없어서 여기로 옴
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
	}//deleteProduct

	public RentalBean makeProductBean(ResultSet rs) throws SQLException {
		RentalBean pb = new RentalBean();
		pb.setRental_prod_num(rs.getInt("rental_prod_num"));
		pb.setCategory_code(rs.getString("category_code"));
		pb.setModel_name(rs.getString("model_name"));
		pb.setDay_price(rs.getInt("day_price"));
		pb.setRental_img(rs.getString("rental_img"));
		pb.setRental_detail(rs.getString("rental_detail"));
		return pb;
	}//makeProductBean

	public int getDays(String start_date, String end_date) {
		int days = -1;
		String sql = "select to_date(?,'YYYY-MM-DD') - to_date(?,'YYYY-MM-DD') + 1 as days from dual";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, end_date);
			pstmt.setString(2, start_date);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				days = rs.getInt("days");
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
		return days;
	}//getDays

	public int insertRental(RentalBean rb) {
		int cnt = -1;
		String sql = "insert into rental(rental_num, mem_num, rental_prod_num, rental_note, rental_cost, "
				+ "rental_method, rental_status, start_date, end_date, reg_date) "
				+ "values(seq_rental.nextval,?,?,?,?,?,'신청완료',to_date(?,'YYYY-MM-DD'),to_date(?,'YYYY-MM-DD'),sysdate)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rb.getMem_num());
			pstmt.setInt(2, rb.getRental_prod_num());
			pstmt.setString(3, rb.getRental_note());
			pstmt.setInt(4, rb.getRental_cost());
			pstmt.setString(5, rb.getRental_method());
			pstmt.setString(6, rb.getStart_date());
			pstmt.setString(7, rb.getEnd_date());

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
	}//insertRental

	public int getLastRentalNum(int mem_num) {
		int num = -1;
		String sql = "select max(rental_num) as num from rental where mem_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				num = rs.getInt("num");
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
		return num;
	}//getLastRentalNum

	String listSql = "select r.rental_num, r.mem_num, r.rental_prod_num, r.rental_note, r.rental_cost, "
			+ "r.rental_method, r.rental_status, "
			+ "to_char(r.start_date,'YYYY-MM-DD') as start_date, "
			+ "to_char(r.end_date,'YYYY-MM-DD') as end_date, "
			+ "to_char(r.reg_date,'YYYY-MM-DD HH24:MI') as reg_date, "
			+ "p.model_name, p.category_code, m.name, m.phone, m.email, m.address "
			+ "from rental r inner join rental_product p on r.rental_prod_num = p.rental_prod_num "
			+ "left outer join members m on r.mem_num = m.mem_num ";

	public ArrayList<RentalBean> getRentalList(int mem_num) {
		ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
		String sql = listSql + "where r.mem_num=? order by r.rental_num desc";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				RentalBean rb = makeRentalBean(rs);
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
	}//getRentalList

	public int insertProduct(RentalBean rb) {
		int cnt = -1;
		String sql = "insert into rental_product(rental_prod_num, category_code, model_name, day_price, rental_img, rental_detail) "
				+ "values(seq_rental_product.nextval,?,?,?,?,?)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, rb.getCategory_code());
			pstmt.setString(2, rb.getModel_name());
			pstmt.setInt(3, rb.getDay_price());
			pstmt.setString(4, rb.getRental_img());
			pstmt.setString(5, rb.getRental_detail());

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
	}//insertProduct(RentalBean)

	public ArrayList<RentalBean> getAllRental(String status) {
		ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
		String sql = listSql;
		if(status != null && !status.equals("")) {
			sql += "where r.rental_status=? ";
		}
		sql += "order by r.rental_num desc";
		try {
			pstmt = conn.prepareStatement(sql);
			if(status != null && !status.equals("")) {
				pstmt.setString(1, status);
			}
			rs = pstmt.executeQuery();
			while(rs.next()) {
				RentalBean rb = makeRentalBean(rs);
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
	}//getAllRental

	public RentalBean selectByRentalNum(int rental_num) {
		RentalBean rb = null;
		String sql = listSql + "where r.rental_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				rb = makeRentalBean(rs);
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
	}//selectByRentalNum

	public int getStatusCount(String status) {
		int cnt = 0;
		String sql = "select count(*) as cnt from rental where rental_status=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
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
		return cnt;
	}//getStatusCount

	public int cancelRental(int rental_num, int mem_num) {
		int cnt = -1;
		String sql = "update rental set rental_status='취소' "
				+ "where rental_num=? and mem_num=? and rental_status='신청완료'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_num);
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
	}//cancelRental

	public int updateRentalNote(int rental_num, int mem_num, String rental_note) {
		int cnt = -1;
		String sql = "update rental set rental_note=? "
				+ "where rental_num=? and mem_num=? and rental_status='신청완료'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, rental_note);
			pstmt.setInt(2, rental_num);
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
	}//updateRentalNote

	public int payRental(int rental_num, int mem_num) {
		int cnt = 0;
		String sql = "update rental set rental_status='결제 완료' "
				+ "where rental_num=? and mem_num=? and rental_status='신청완료'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_num);
			pstmt.setInt(2, mem_num);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
			cnt = -1;
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}//payRental

	public int updateStatus(int rental_num, String rental_status) {
		int cnt = -1;
		String sql = "update rental set rental_status=? where rental_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, rental_status);
			pstmt.setInt(2, rental_num);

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
	}//updateStatus

	public int updateRentalStatus(int rental_num, String rental_status) {
		return updateStatus(rental_num, rental_status);
	}//updateRentalStatus

	public RentalBean makeRentalBean(ResultSet rs) throws SQLException {
		RentalBean rb = new RentalBean();
		rb.setRental_num(rs.getInt("rental_num"));
		rb.setMem_num(rs.getInt("mem_num"));
		rb.setRental_prod_num(rs.getInt("rental_prod_num"));
		rb.setRental_note(rs.getString("rental_note"));
		rb.setRental_cost(rs.getInt("rental_cost"));
		rb.setRental_method(rs.getString("rental_method"));
		rb.setRental_status(rs.getString("rental_status"));
		rb.setStart_date(rs.getString("start_date"));
		rb.setEnd_date(rs.getString("end_date"));
		rb.setReg_date(rs.getString("reg_date"));
		rb.setModel_name(rs.getString("model_name"));
		rb.setCategory_code(rs.getString("category_code"));
		rb.setName(rs.getString("name"));
		rb.setPhone(rs.getString("phone"));
		rb.setEmail(rs.getString("email"));
		rb.setAddress(rs.getString("address"));
		return rb;
	}//makeRentalBean

	public int countRental(String[] statuses, String deviceType, String keyword) {
		int count = 0;

		ArrayList<String> params = new ArrayList<String>();
		String sql = "select count(*) from rental rn "
				   + "left join rental_product rp on rn.rental_prod_num = rp.rental_prod_num "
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
			sql += "and upper(rp.category_code) = upper(?) ";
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
	}//countRental

	public ArrayList<RentalBean> selectRentalPaging(int startRow, int endRow, String[] statuses, String deviceType, String keyword) {
		ArrayList<RentalBean> list = new ArrayList<RentalBean>();
		ArrayList<String> params = new ArrayList<String>();

		String innerSql = "select rn.* from rental rn "
						+ "left join rental_product rp on rn.rental_prod_num = rp.rental_prod_num "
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
			innerSql += "and upper(rp.category_code) = upper(?) ";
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

	public RentalBean selectRentalByNum(int rental_num) {
		RentalBean rb = null;
		String sql = "select * from rental where rental_num = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_num);
			rs = pstmt.executeQuery();

			if(rs.next()) {
				rb = new RentalBean();
				rb.setRental_num(rs.getInt("rental_num"));
				rb.setMem_num(rs.getInt("mem_num"));
				rb.setRental_prod_num(rs.getInt("rental_prod_num"));
				rb.setRental_note(rs.getString("rental_note"));
				rb.setRental_cost(rs.getInt("rental_cost"));
				rb.setRental_method(rs.getString("rental_method"));
				rb.setRental_status(rs.getString("rental_status"));
				rb.setStart_date(rs.getDate("start_date") != null ? rs.getDate("start_date").toString() : "-");
				rb.setEnd_date(rs.getDate("end_date") != null ? rs.getDate("end_date").toString() : "-");
				rb.setReg_date(rs.getDate("reg_date") != null ? rs.getDate("reg_date").toString() : "-");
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

		return rb;
	}

	// 1. 대여 상품 총 개수 조회 (RENTAL_PRODUCT)
	public int countRentalProduct(String searchType, String keyword) {
		int count = 0;
		ArrayList<String> params = new ArrayList<String>();
		String sql = "select count(*) from rental_product where 1=1 ";

		if (keyword != null && !keyword.isEmpty()) {
			if ("model".equals(searchType)) {
				sql += "and lower(model_name) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if ("category".equals(searchType)) {
				sql += "and lower(category_code) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if ("pnum".equals(searchType)) {
				sql += "and to_char(rental_prod_num) like ? ";
				params.add("%" + keyword + "%");
			} else {
				sql += "and (lower(model_name) like lower(?) or lower(category_code) like lower(?) or to_char(rental_prod_num) like ?) ";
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

	// 2. 대여 상품 페이징 목록 조회 (RENTAL_PRODUCT)
	public ArrayList<RentalBean> selectRentalProductPaging(int startRow, int endRow, String searchType, String keyword) {
		ArrayList<RentalBean> list = new ArrayList<RentalBean>();
		ArrayList<String> params = new ArrayList<String>();
		String innerSql = "select * from rental_product where 1=1 ";

		if (keyword != null && !keyword.isEmpty()) {
			if ("model".equals(searchType)) {
				innerSql += "and lower(model_name) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if ("category".equals(searchType)) {
				innerSql += "and lower(category_code) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if ("pnum".equals(searchType)) {
				innerSql += "and to_char(rental_prod_num) like ? ";
				params.add("%" + keyword + "%");
			} else {
				innerSql += "and (lower(model_name) like lower(?) or lower(category_code) like lower(?) or to_char(rental_prod_num) like ?) ";
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
			}
		}

		innerSql += "order by rental_prod_num desc";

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
				RentalBean rb = new RentalBean();
				rb.setRental_prod_num(rs.getInt("rental_prod_num"));
				rb.setCategory_code(rs.getString("category_code"));
				rb.setModel_name(rs.getString("model_name"));
				rb.setDay_price(rs.getInt("day_price"));
				rb.setRental_img(rs.getString("rental_img"));
				rb.setRental_detail(rs.getString("rental_detail"));
				list.add(rb);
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

	public int updateRental(int num, String stat, String note) {
		int cnt = -1;
		String sql = "update rental set rental_note = ?, rental_status = ? where rental_num = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, note);
			pstmt.setString(2, stat);
			pstmt.setInt(3, num);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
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

	public RentalBean selectRentalProductByNum(int rental_prod_num) {
		RentalBean rpb = null;
		String sql = "select * from rental_product where rental_prod_num = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_prod_num);
			rs = pstmt.executeQuery();

			if (rs.next()) {
				rpb = new RentalBean();
				rpb.setRental_prod_num(rs.getInt("rental_prod_num"));
				rpb.setCategory_code(rs.getString("category_code"));
				rpb.setModel_name(rs.getString("model_name"));
				rpb.setDay_price(rs.getInt("day_price"));
				rpb.setRental_img(rs.getString("rental_img"));
				rpb.setRental_detail(rs.getString("rental_detail"));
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
		return rpb;
	}

	// 2. 대여 물품 수정
	public int updateRentalProduct(RentalBean rpb) {
		int cnt = 0;
		String sql = "update rental_product set category_code = ?, model_name = ?, day_price = ?, rental_img = ?, rental_detail = ? "
				   + "where rental_prod_num = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, rpb.getCategory_code());
			pstmt.setString(2, rpb.getModel_name());
			pstmt.setInt(3, rpb.getDay_price());
			pstmt.setString(4, rpb.getRental_img());
			pstmt.setString(5, rpb.getRental_detail());
			pstmt.setInt(6, rpb.getRental_prod_num());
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

	// 3. 대여 물품 삭제
	public int deleteRentalProduct(int rental_prod_num) {
		int cnt = 0;
		String sql = "delete from rental_product where rental_prod_num = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, rental_prod_num);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 2292) {
				cnt = -2; // 이미 대여 신청 기록이 있는 물품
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
}