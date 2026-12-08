package product;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;



public class ProductDao {
	
	private static ProductDao pdao = null;
	
	public static ProductDao getInstance() {
		
		if(pdao == null) {
			pdao = new ProductDao();
		}
		return pdao;
	}
	
	
	
	
	Context initContext;
	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;
	int cnt = -1;
	
	private ProductDao(){
		try {
			initContext = new InitialContext();
			Context envContext = (Context)initContext.lookup("java:comp/env");
			DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		
	} // 생성자
	
	public int insertProduct(ProductBean pb) {
		
		String sql = "insert into product(prod_num, category_code, prod_name, company, price,"
				+ "stock, spec_detail, prod_img, prod_stat, prod_date) values(seq_product.nextval, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, pb.getCategory_code());
			pstmt.setString(2, pb.getProd_name());
			pstmt.setString(3, pb.getCompany());
			pstmt.setInt(4, pb.getPrice());
			pstmt.setInt(5, pb.getStock());
			pstmt.setString(6, pb.getSpec_detail());
			pstmt.setString(7, pb.getProd_img());
			pstmt.setString(8, pb.getProd_stat());
			pstmt.setString(9, pb.getProd_date());
			
			cnt = pstmt.executeUpdate();
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
				try {
					if(pstmt!=null)
						pstmt.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
		}
		
		return cnt;
	} // insertProduct 상품 등록폼에서 삽입
	
	public ArrayList<ProductBean> selectAllProduct() {
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from product";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				ProductBean pb = new ProductBean();
				
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code")); 
				pb.setProd_name(rs.getString("prod_name")); 
				pb.setCompany(rs.getString("company")); 
				pb.setPrice(rs.getInt("price")); 
				pb.setStock(rs.getInt("stock")); 
				pb.setSpec_detail(rs.getString("spec_detail")); 
				pb.setProd_img(rs.getString("prod_img")); 
				pb.setProd_stat(rs.getString("prod_stat")); 
				pb.setProd_date(rs.getString("prod_date")); 
				
				plist.add(pb);
			
			}
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return plist;
	
	} // selectAllProduct
	
	public ProductBean selectByNum(int prod_num) {
		
		ProductBean pb = null;
		
		String sql = "select * from product where prod_num=?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setInt(1, prod_num);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				pb = new ProductBean();
				
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code")); 
				pb.setProd_name(rs.getString("prod_name")); 
				pb.setCompany(rs.getString("company")); 
				pb.setPrice(rs.getInt("price")); 
				pb.setStock(rs.getInt("stock")); 
				pb.setSpec_detail(rs.getString("spec_detail")); 
				pb.setProd_img(rs.getString("prod_img")); 
				pb.setProd_stat(rs.getString("prod_stat")); 
				pb.setProd_date(rs.getString("prod_date")); 
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return pb;
		
	} // selectByNum
	
	public ArrayList<ProductBean> filterSearchProduct(String cate, String spec) {
		
		String[] specSplit = spec.split("\\|");
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from product where category_code=? and spec_detail like ?";
		
		for(int i=0; i<specSplit.length-1; i++) {
			sql += " and spec_detail like ?";
		}
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, cate);
			
			for(int i=0; i<specSplit.length; i++) {
				pstmt.setString(i+2, "%"+ specSplit[i] + "%"); 
			}
			
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				
				ProductBean pb = new ProductBean();
				
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code")); 
				pb.setProd_name(rs.getString("prod_name")); 
				pb.setCompany(rs.getString("company")); 
				pb.setPrice(rs.getInt("price")); 
				pb.setStock(rs.getInt("stock")); 
				pb.setSpec_detail(rs.getString("spec_detail")); 
				pb.setProd_img(rs.getString("prod_img")); 
				pb.setProd_stat(rs.getString("prod_stat")); 
				pb.setProd_date(rs.getString("prod_date")); 
				
				plist.add(pb);
			}
	
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return plist;
	} // 상품 필터 검색
	
	public ArrayList<ProductBean> sortProduct(String order) {
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql="";
		
		if(order.equals("new")) {
			sql += "select * from product order by prod_num desc";
		}else if(order.equals("expensive")) {
			sql += "select * from product order by price desc";
		}else if(order.equals("cheap")) {
			sql += "select * from product order by price asc";
		}
		
		
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				
				ProductBean pb = new ProductBean();
				
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code")); 
				pb.setProd_name(rs.getString("prod_name")); 
				pb.setCompany(rs.getString("company")); 
				pb.setPrice(rs.getInt("price")); 
				pb.setStock(rs.getInt("stock")); 
				pb.setSpec_detail(rs.getString("spec_detail")); 
				pb.setProd_img(rs.getString("prod_img")); 
				pb.setProd_stat(rs.getString("prod_stat")); 
				pb.setProd_date(rs.getString("prod_date")); 
				
				plist.add(pb);
				
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return plist;
		
	} // 상품 정렬
	
	public ArrayList<ProductBean> searchProductKeyUp(String search) {
		
		String searchUpper = search.toUpperCase();
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from product where upper(prod_name) like ?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, searchUpper+"%");
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				
				ProductBean pb = new ProductBean();
				
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code")); 
				pb.setProd_name(rs.getString("prod_name")); 
				pb.setCompany(rs.getString("company")); 
				pb.setPrice(rs.getInt("price")); 
				pb.setStock(rs.getInt("stock")); 
				pb.setSpec_detail(rs.getString("spec_detail")); 
				pb.setProd_img(rs.getString("prod_img")); 
				pb.setProd_stat(rs.getString("prod_stat")); 
				pb.setProd_date(rs.getString("prod_date")); 
				
				plist.add(pb);
				
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return plist;
	} // 검색 키보드 뗄때마다 조회
	
	public int deleteProduct(int prod_num) {
		
		String sql = "delete from product where prod_num=?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setInt(1, prod_num);
			
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return cnt;
	} // 상품 삭제
	
	
	

	
	
	

	
	
	
}
