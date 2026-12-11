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

// 주문 DB 처리 (ORDERS, ORDERS_ITEM)
public class OrderDao {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static OrderDao odao;
	Context initContext;

	// 대여 주문용으로 ORDERS_ITEM.prod_num에 넣을 PRODUCT 테이블의 상품 번호 (실제 존재하는 prod_num으로 변경하세요)
	private static final int RENTAL_ORDER_PROD_NUM = 1;

	public static OrderDao getInstance() {
		if (odao == null) {
			odao = new OrderDao();
		}
		return odao;
	}

	private OrderDao() {
		try {
			initContext = new InitialContext();
			Context envContext = (Context) initContext.lookup("java:comp/env");
			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	// 주문서에 미리 채울 회원 정보
	public OrderBean getMemberInfo(int mem_num) {
		OrderBean ob = new OrderBean();
		String sql = "select name, phone, address from members where mem_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				ob.setReceiver(rs.getString("name"));
				ob.setPhone(rs.getString("phone"));
				ob.setAddress(rs.getString("address"));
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
		return ob;
	}

	// 주문 저장 + 재고 줄이기
	public int insertOrder(OrderBean ob, Vector<CartItem> clist) {

		int cnt = -1;

		int total_price = 0;
		for (CartItem item : clist) {
			total_price += item.getTotalPrice();
		}

		String sql = "insert into orders(order_num, mem_num, receiver, phone, address, total_price, order_status, order_date, order_type) "
				+ "values(seq_orders.nextval, ?, ?, ?, ?, ?, '주문완료', sysdate, '상품')";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, ob.getMem_num());
			pstmt.setString(2, ob.getReceiver());
			pstmt.setString(3, ob.getPhone());
			pstmt.setString(4, ob.getAddress());
			pstmt.setInt(5, total_price);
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

		String sqlItem = "insert into orders_item(oitem_num, order_num, prod_num, qty, unit_price) "
				+ "values(seq_orders_item.nextval, seq_orders.currval, ?, ?, ?)";
		String sqlStock = "update product set stock = stock - ? where prod_num=?";

		for (CartItem item : clist) {
			try {
				pstmt = conn.prepareStatement(sqlItem);
				pstmt.setInt(1, item.getProd_num());
				pstmt.setInt(2, item.getQty());
				pstmt.setInt(3, item.getPrice());
				cnt += pstmt.executeUpdate();
				pstmt.close();

				pstmt = conn.prepareStatement(sqlStock);
				pstmt.setInt(1, item.getQty());
				pstmt.setInt(2, item.getProd_num());
				pstmt.executeUpdate();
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

	// 대여 내역 -> 주문 테이블(ORDERS, ORDERS_ITEM) 저장
	public int insertRentalOrder(int mem_num, String receiver, String phone, String address, int total_price) {
		int cnt = -1;

		String sql = "insert into orders(order_num, mem_num, receiver, phone, address, total_price, order_status, order_date, order_type) "
				+ "values(seq_orders.nextval, ?, ?, ?, ?, ?, '주문완료', sysdate, '대여')";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			pstmt.setString(2, receiver);
			pstmt.setString(3, phone);
			pstmt.setString(4, address);
			pstmt.setInt(5, total_price);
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

		if (cnt <= 0) {
			return -1;
		}

		String sqlItem = "insert into orders_item(oitem_num, order_num, prod_num, qty, unit_price) "
				+ "values(seq_orders_item.nextval, seq_orders.currval, ?, 1, ?)";
		try {
			pstmt = conn.prepareStatement(sqlItem);
			pstmt.setInt(1, RENTAL_ORDER_PROD_NUM);
			pstmt.setInt(2, total_price);
			cnt += pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
			cnt = -1;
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

	// 내 주문 목록
	public ArrayList<OrderBean> getOrderList(int mem_num) {
		ArrayList<OrderBean> lists = new ArrayList<OrderBean>();
		String sql = "select * from orders where mem_num=? order by order_num desc";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				lists.add(makeOrderBean(rs));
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

	// 내 주문 개수 (페이징용)
	public int getMyOrderCount(int mem_num) {
		int count = 0;
		String sql = "select count(*) as cnt from orders where mem_num=?";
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

	// 내 주문 목록 (페이징)
	public ArrayList<OrderBean> getMyOrderList(int mem_num, int start, int end) {
		ArrayList<OrderBean> lists = new ArrayList<OrderBean>();
		String sql = "select order_num, mem_num, receiver, phone, address, total_price, order_status, order_date, order_type ";
		sql += "from (select rownum as rank, order_num, mem_num, receiver, phone, address, total_price, order_status, order_date, order_type ";
		sql += "from (select order_num, mem_num, receiver, phone, address, total_price, order_status, order_date, order_type ";
		sql += "from orders where mem_num=? ";
		sql += "order by order_num desc)) ";
		sql += "where rank between ? and ? ";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mem_num);
			pstmt.setInt(2, start);
			pstmt.setInt(3, end);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				lists.add(makeOrderBean(rs));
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

	// 주문 취소 + 상품 주문이면 재고 복구 / 대여 주문이면 대여 상태 복구(재결제 가능하도록)
	public int cancelOrder(int order_num, int mem_num) {
		int cnt = -1;
		String orderType = null;
		int totalPrice = 0;

		OrderBean ob = getOrder(order_num);
		if (ob != null) {
			orderType = ob.getOrder_type();
			totalPrice = ob.getTotal_price();
		}

		String sql = "update orders set order_status='주문취소' "
				+ "where order_num=? and mem_num=? and order_status='주문완료'";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, order_num);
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

		if (cnt <= 0) {
			return cnt;
		}

		if ("대여".equals(orderType)) {
			String sqlRental = "update rental set rental_status='취소' "
					+ "where rental_num = ("
					+ "  select max(rental_num) from rental "
					+ "  where mem_num=? and rental_cost=? and rental_status='결제 완료'"
					+ ")";
			try {
				pstmt = conn.prepareStatement(sqlRental);
				pstmt.setInt(1, mem_num);
				pstmt.setInt(2, totalPrice);
				pstmt.executeUpdate();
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

		ArrayList<OrderItemBean> items = getOrderDetail(order_num);

		String sqlStock = "update product set stock = stock + ? where prod_num=?";
		for (OrderItemBean ib : items) {
			try {
				pstmt = conn.prepareStatement(sqlStock);
				pstmt.setInt(1, ib.getQty());
				pstmt.setInt(2, ib.getProd_num());
				pstmt.executeUpdate();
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

	// 통계: 최근 7일 날짜별 매출 (취소 주문 제외, 주문 없는 날은 0)
	public ArrayList<StatBean> getDailySales() {
		ArrayList<StatBean> lists = new ArrayList<StatBean>();
		String sql = "select to_char(trunc(sysdate) - ?, 'MM/DD') as day, nvl(sum(total_price), 0) as amount "
				+ "from orders "
				+ "where order_status != '주문취소' and trunc(order_date) = trunc(sysdate) - ?";
		for (int i = 6; i >= 0; i--) {
			try {
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, i);
				pstmt.setInt(2, i);
				rs = pstmt.executeQuery();
				if (rs.next()) {
					StatBean sb = new StatBean();
					sb.setLabel(rs.getString("day"));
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
		}
		return lists;
	}

	// 통계: 실제 주문된 수량 TOP 10 (취소 주문 제외)
	public ArrayList<StatBean> getTopSales() {
		ArrayList<StatBean> lists = new ArrayList<StatBean>();
		String sql = "select prod_name, total_qty "
				+ "from (select p.prod_name, sum(i.qty) as total_qty "
				+ "from orders_item i inner join product p on i.prod_num = p.prod_num "
				+ "inner join orders o on i.order_num = o.order_num "
				+ "where o.order_status != '주문취소' "
				+ "group by p.prod_name "
				+ "order by total_qty desc) "
				+ "where rownum <= 10";
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				StatBean sb = new StatBean();
				sb.setLabel(rs.getString("prod_name"));
				sb.setValue(rs.getInt("total_qty"));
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

	// 통계: 재고 부족 상품 (판매중이면서 재고가 limit개 이하)
	public ArrayList<ProductBean> getLowStock(int limit) {
		ArrayList<ProductBean> lists = new ArrayList<ProductBean>();
		String sql = "select prod_num, category_code, prod_name, company, stock, prod_stat "
				+ "from product "
				+ "where stock <= ? and (prod_stat is null or prod_stat = '판매중') "
				+ "order by stock asc, prod_num asc";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, limit);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				ProductBean pb = new ProductBean();
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code"));
				pb.setProd_name(rs.getString("prod_name"));
				pb.setCompany(rs.getString("company"));
				pb.setStock(rs.getInt("stock"));
				pb.setProd_stat(rs.getString("prod_stat"));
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

	// 주문 1건 정보
	public OrderBean getOrder(int order_num) {
		OrderBean ob = null;
		String sql = "select * from orders where order_num=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, order_num);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				ob = makeOrderBean(rs);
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
		return ob;
	}

	// 주문에 담긴 상품 목록
	public ArrayList<OrderItemBean> getOrderDetail(int order_num) {
		ArrayList<OrderItemBean> lists = new ArrayList<OrderItemBean>();
		String sql = "select i.oitem_num, i.order_num, i.prod_num, i.qty, i.unit_price, "
				+ "p.category_code, p.prod_name, p.company "
				+ "from orders_item i inner join product p on i.prod_num = p.prod_num "
				+ "where i.order_num=? "
				+ "order by i.oitem_num";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, order_num);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				OrderItemBean ib = new OrderItemBean();
				ib.setOitem_num(rs.getInt("oitem_num"));
				ib.setOrder_num(rs.getInt("order_num"));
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

	// 통계: 전체 주문 건수
	public int getOrderCount() {
		int cnt = 0;
		String sql = "select count(*) as cnt from orders where order_status != '주문취소'";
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

	// 통계: 전체 주문 매출
	public int getOrderTotal() {
		int total = 0;
		String sql = "select nvl(sum(total_price), 0) as total from orders where order_status != '주문취소'";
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

	// 통계: 카테고리별 주문 매출
	public ArrayList<StatBean> getCategorySales() {
		ArrayList<StatBean> lists = new ArrayList<StatBean>();
		String sql = "select p.category_code, sum(i.unit_price * i.qty) as amount "
				+ "from orders_item i inner join product p on i.prod_num = p.prod_num "
				+ "inner join orders o on i.order_num = o.order_num "
				+ "where o.order_status != '주문취소' "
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

	// ResultSet 한 줄을 OrderBean으로
	public OrderBean makeOrderBean(ResultSet rs) throws SQLException {
		OrderBean ob = new OrderBean();
		ob.setOrder_num(rs.getInt("order_num"));
		ob.setMem_num(rs.getInt("mem_num"));
		ob.setReceiver(rs.getString("receiver"));
		ob.setPhone(rs.getString("phone"));
		ob.setAddress(rs.getString("address"));
		ob.setTotal_price(rs.getInt("total_price"));
		ob.setOrder_status(rs.getString("order_status"));
		ob.setOrder_date(rs.getTimestamp("order_date"));
		ob.setOrder_type(rs.getString("order_type"));
		return ob;
	}
}