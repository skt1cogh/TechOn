package product;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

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
				+ "stock, spec_detail, prod_img) values(seq_product.nextval, ?, ?, ?, ?, ?, ?, ?)";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, pb.getCategory_code());
			pstmt.setString(2, pb.getProd_name());
			pstmt.setString(3, pb.getCompany());
			pstmt.setInt(4, pb.getPrice());
			pstmt.setInt(5, pb.getStock());
			pstmt.setString(6, pb.getSpec_detail());
			pstmt.setString(7, pb.getProd_img());
			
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
	

	
	
	
}
