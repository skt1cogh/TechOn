package product;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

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
	
	
	
}
