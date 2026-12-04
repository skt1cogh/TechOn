package estimate;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Vector;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

// 견적서 DB 처리 (ESTIMATE, ESTIMATE_ITEM)
// Minimall의 ProductDao, OrdersDao와 같은 구조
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
	}//getInstance

	private EstimateDao() {
		try {
			initContext = new InitialContext();
			Context envContext = (Context) initContext.lookup("java:comp/env");
			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}//EstimateDao

	// 장바구니에 담을 상품 정보 가져오기
	// ※ 임시 메서드: 파트 2의 ProductDao가 완성되면 그쪽 메서드로 바꾸기
	public CartItem getProduct(String prod_num) {
		CartItem item = null;
		String sql = "select * from product where prod_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, Integer.parseInt(prod_num));
			rs = pstmt.executeQuery();
			if (rs.next()) {
				item = new CartItem();
				item.setProd_num(rs.getInt("prod_num"));
				item.setCategory_code(rs.getString("category_code"));
				item.setProd_name(rs.getString("prod_name"));
				item.setCompany(rs.getString("company"));
				item.setPrice(rs.getInt("price"));
				item.setStock(rs.getInt("stock"));
				item.setProd_img(rs.getString("prod_img"));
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
		return item;
	}//getProduct

	// 견적서 저장
	// 1) ESTIMATE에 견적서 1개 insert (seq_estimate.nextval)
	// 2) 장바구니 상품 수만큼 ESTIMATE_ITEM에 insert
	//    → 방금 만든 견적서 번호는 seq_estimate.currval로 가져옴 (게시판 ref = board_seq.currval과 같은 방법)
	public int insertEstimate(int mem_num, String est_title, Vector<CartItem> clist) {

		int cnt = -1;

		// 총 금액 계산
		int total_price = 0;
		for (CartItem item : clist) {
			total_price += item.getTotalPrice();
		}

		// 1) 견적서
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

		if (cnt == -1) { // 견적서 저장이 실패하면 품목은 저장하지 않음
			return cnt;
		}

		// 2) 품목 (OrdersDao.insertOrder처럼 for문으로 한 줄씩)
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
		}//for

		return cnt;
	}//insertEstimate
}
