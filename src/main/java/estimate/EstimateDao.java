package estimate;

import product.ProductBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Vector;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

// 견적서 DB 처리 (ESTIMATE, ESTIMATE_ITEM)
public class EstimateDao {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static EstimateDao edao;
	Context initContext;

	public static EstimateDao getInstance() {
		if (edao == null) {
			edao = new EstimateDao();
		}
		return edao;
	}

	private EstimateDao() {
		try {
			initContext = new InitialContext();
			Context envContext = (Context) initContext.lookup("java:comp/env");
			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	// 견적서 저장
	public int insertEstimate(int mem_num, String est_title, Vector<CartItem> clist) {

		int cnt = -1;

		int total_price = 0;
		for (CartItem item : clist) {
			total_price += item.getTotalPrice();
		}

		String sql = "insert into estimate(est_num, mem_num, est_title, total_price, reg_date) "
				+ "values(seq_estimate.nextval, ?, ?, ?, sysdate)";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			pstmt.setString(2, est_title);
			pstmt.setInt(3, total_price);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		if (cnt == -1) {
			return cnt;
		}

		sql = "insert into estimate_item(item_num, est_num, prod_num, qty, unit_price) "
				+ "values(seq_estimate_item.nextval, seq_estimate.currval, ?, ?, ?)";
		for (CartItem item : clist) {
			try {
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, item.getProd_num());
				pstmt.setInt(2, item.getQty());
				pstmt.setInt(3, item.getPrice());
				cnt += pstmt.executeUpdate();
			} catch (SQLException e) {
				e.printStackTrace();
			} finally {
				try {
					if (pstmt != null)
						pstmt.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		}

		return cnt;
	}

	// 내 견적서 목록
	public ArrayList<EstimateBean> getEstimateList(int mem_num) {
		ArrayList<EstimateBean> lists = new ArrayList<EstimateBean>();
		String sql = "select * from estimate where mem_num=? order by est_num desc";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				lists.add(makeEstimateBean(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 내 견적서 개수 (페이징용)
	public int getMyEstimateCount(int mem_num) {
		int count = 0;
		String sql = "select count(*) as cnt from estimate where mem_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				count = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return count;
	}

	// 내 견적서 목록 (페이징)
	public ArrayList<EstimateBean> getMyEstimateList(int mem_num, int start, int end) {
		ArrayList<EstimateBean> lists = new ArrayList<EstimateBean>();
		String sql = "select est_num, mem_num, est_title, total_price, reg_date ";
		sql += "from (select rownum as rank, est_num, mem_num, est_title, total_price, reg_date ";
		sql += "from (select est_num, mem_num, est_title, total_price, reg_date ";
		sql += "from estimate where mem_num=? ";
		sql += "order by est_num desc)) ";
		sql += "where rank between ? and ? ";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			pstmt.setInt(2, start);
			pstmt.setInt(3, end);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				lists.add(makeEstimateBean(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 조립 옵션 목록 (상품 테이블의 OPTION 분류, 판매중 또는 숨김)
	// 숨김 : 상품 목록에는 안 보이고 장바구니 옵션 칸에서만 보이게 할 때 사용
	public ArrayList<ProductBean> getOptions() {
		ArrayList<ProductBean> lists = new ArrayList<ProductBean>();
		String sql = "select prod_num, prod_name, price "
				+ "from product "
				+ "where category_code = 'OPTION' and (prod_stat is null or prod_stat in ('판매중', '숨김')) "
				+ "order by prod_num";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				ProductBean pb = new ProductBean();
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setProd_name(rs.getString("prod_name"));
				pb.setPrice(rs.getInt("price"));
				lists.add(pb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 견적서 1개 정보
	public EstimateBean getEstimate(int est_num) {
		EstimateBean eb = null;
		String sql = "select * from estimate where est_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, est_num);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				eb = makeEstimateBean(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return eb;
	}

	// 견적서에 담긴 품목 목록
	public ArrayList<EstimateItemBean> getEstimateDetail(int est_num) {
		ArrayList<EstimateItemBean> lists = new ArrayList<EstimateItemBean>();
		String sql = "select i.item_num, i.est_num, i.prod_num, i.qty, i.unit_price, "
				+ "p.category_code, p.prod_name, p.company "
				+ "from estimate_item i inner join product p on i.prod_num = p.prod_num "
				+ "where i.est_num=? "
				+ "order by i.item_num";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, est_num);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				EstimateItemBean ib = new EstimateItemBean();
				ib.setItem_num(rs.getInt("item_num"));
				ib.setEst_num(rs.getInt("est_num"));
				ib.setProd_num(rs.getInt("prod_num"));
				ib.setQty(rs.getInt("qty"));
				ib.setUnit_price(rs.getInt("unit_price"));
				ib.setCategory_code(rs.getString("category_code"));
				ib.setProd_name(rs.getString("prod_name"));
				ib.setCompany(rs.getString("company"));
				lists.add(ib);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 견적서 삭제
	public int deleteEstimate(int est_num, int mem_num) {
		int cnt = -1;
		String sql = "delete from estimate where est_num=? and mem_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, est_num);
			pstmt.setInt(2, mem_num);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}

	// 통계: 인기 부품 TOP 10
	public ArrayList<StatBean> getTopProducts() {
		ArrayList<StatBean> lists = new ArrayList<StatBean>();
		String sql = "select prod_name, cnt from "
				+ "(select p.prod_name, sum(i.qty) as cnt "
				+ "from estimate_item i inner join product p on i.prod_num = p.prod_num "
				+ "where p.category_code != 'OPTION' "
				+ "group by p.prod_name "
				+ "order by cnt desc) "
				+ "where rownum <= 10";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				StatBean sb = new StatBean();
				sb.setLabel(rs.getString("prod_name"));
				sb.setValue(rs.getInt("cnt"));
				lists.add(sb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 통계: 카테고리별 견적 금액
	public ArrayList<StatBean> getCategoryAmount() {
		ArrayList<StatBean> lists = new ArrayList<StatBean>();
		String sql = "select p.category_code, sum(i.unit_price * i.qty) as amount "
				+ "from estimate_item i inner join product p on i.prod_num = p.prod_num "
				+ "group by p.category_code "
				+ "order by amount desc";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				StatBean sb = new StatBean();
				sb.setLabel(rs.getString("category_code"));
				sb.setValue(rs.getInt("amount"));
				lists.add(sb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 통계: 전체 견적서 수
	public int getEstimateCount() {
		int cnt = 0;
		String sql = "select count(*) as cnt from estimate";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}

	// 통계: 전체 견적 금액
	public int getEstimateTotal() {
		int total = 0;
		String sql = "select nvl(sum(total_price), 0) as total from estimate";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				total = rs.getInt("total");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return total;
	}

	// ResultSet 한 줄을 EstimateBean으로
	public EstimateBean makeEstimateBean(ResultSet rs) throws SQLException {
		EstimateBean eb = new EstimateBean();
		eb.setEst_num(rs.getInt("est_num"));
		eb.setMem_num(rs.getInt("mem_num"));
		eb.setEst_title(rs.getString("est_title"));
		eb.setTotal_price(rs.getInt("total_price"));
		eb.setReg_date(rs.getTimestamp("reg_date"));
		return eb;
	}
}
