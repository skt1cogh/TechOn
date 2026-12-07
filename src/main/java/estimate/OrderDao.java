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

// 주문 DB 처리 (ORDERS, ORDERS_ITEM)
public class OrderDao {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static OrderDao odao;
	Context initContext;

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

		String sql = "insert into orders(order_num, mem_num, receiver, phone, address, total_price, order_status, order_date) "
				+ "values(seq_orders.nextval, ?, ?, ?, ?, ?, '주문완료', sysdate)";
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
		String sql = "select count(*) as cnt from orders";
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
		String sql = "select sum(total_price) as total from orders";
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
		return ob;
	}
}
