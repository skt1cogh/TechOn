package estimate;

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
				item.setSpec_detail(rs.getString("spec_detail"));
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


	// 카테고리 + 검색어에 맞는 상품 개수 (페이지 나누기용, 게시판 getArticleCount와 같은 역할)
	public int getProductCount(String category_code, String keyword) {
		int cnt = 0;
		String sql = "select count(*) as cnt from product where category_code=? and prod_name like ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, category_code);
			pstmt.setString(2, "%" + keyword + "%");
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
	}//getProductCount

	// 카테고리 + 검색어 + 정렬 + 페이지에 맞는 상품 목록
	// 게시판 getArticles(start, end)와 같은 rownum 방법으로 start~end번째만 가져옴
	// sort : new(신상품순), low(낮은가격순), high(높은가격순), name(이름순)
	public ArrayList<CartItem> getProductList(String category_code, String keyword, String sort, int start, int end) {
		ArrayList<CartItem> lists = new ArrayList<CartItem>();

		String order = "prod_num desc"; // 기본: 신상품순
		if (sort.equals("low")) {
			order = "price asc";
		} else if (sort.equals("high")) {
			order = "price desc";
		} else if (sort.equals("name")) {
			order = "prod_name asc";
		}

		String sql = "select * from "
				+ "(select rownum as rank, p.* from "
				+ "(select * from product where category_code=? and prod_name like ? order by " + order + ") p) "
				+ "where rank between ? and ?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, category_code);
			pstmt.setString(2, "%" + keyword + "%");
			pstmt.setInt(3, start);
			pstmt.setInt(4, end);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				CartItem item = new CartItem();
				item.setProd_num(rs.getInt("prod_num"));
				item.setCategory_code(rs.getString("category_code"));
				item.setProd_name(rs.getString("prod_name"));
				item.setCompany(rs.getString("company"));
				item.setPrice(rs.getInt("price"));
				item.setStock(rs.getInt("stock"));
				item.setProd_img(rs.getString("prod_img"));
				item.setSpec_detail(rs.getString("spec_detail"));
				lists.add(item);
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
	}//getProductList

	// 견적서 저장
	// 1) ESTIMATE에 견적서 1개 insert (seq_estimate.nextval)
	// 2) 장바구니 상품 수만큼 ESTIMATE_ITEM에 insert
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

	// 내 견적서 목록 (최신순)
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
	}//getEstimateList

	// 견적서 1개 (상세보기 위쪽 제목, 금액, 날짜)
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
	}//getEstimate

	// 견적서에 들어 있는 품목들 (상세보기 표)
	// estimate_item과 product를 join해서 상품명, 제조사도 같이 가져옴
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
	}//getEstimateDetail

	// 견적서 삭제 (본인 것만 지워지도록 mem_num도 같이 확인)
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
	}//deleteEstimate

	// ===== 관리자 통계 =====

	// 인기 부품 TOP 10: 견적서에 많이 들어간 부품 (조립 옵션은 빼고)
	// 게시판 목록의 rownum과 같은 방법으로 위에서 10개만 자름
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
	}//getTopProducts

	// 카테고리별 견적 금액 합계 (단가 * 수량을 카테고리별로 더함)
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
	}//getCategoryAmount

	// 전체 견적서 수, 전체 견적 금액 (통계 화면 위쪽 숫자)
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
	}//getEstimateCount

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
	}//getEstimateTotal

	// ResultSet 한 줄 → EstimateBean (ProductDao의 makeProductBean과 같은 방법)
	public EstimateBean makeEstimateBean(ResultSet rs) throws SQLException {
		EstimateBean eb = new EstimateBean();
		eb.setEst_num(rs.getInt("est_num"));
		eb.setMem_num(rs.getInt("mem_num"));
		eb.setEst_title(rs.getString("est_title"));
		eb.setTotal_price(rs.getInt("total_price"));
		eb.setReg_date(rs.getTimestamp("reg_date"));
		return eb;
	}//makeEstimateBean
}
