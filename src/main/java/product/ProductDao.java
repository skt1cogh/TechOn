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

		String sql = "select * from product order by prod_num desc"; 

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

	public int countProduct() {
		int count = 0;
		String sql = "select count(*) from product";

		try {
			pstmt = conn.prepareStatement(sql);

			rs = pstmt.executeQuery();

			while(rs.next()) {
				count = rs.getInt(1);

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
		return count;
	}
	
	public int countProduct(String[] categories, String[] statuses, String searchType, String keyword) {
		int count = 0;
		ArrayList<String> params = new ArrayList<String>();
		String sql = "select count(*) from product where 1=1 ";

		if(categories != null && categories.length > 0) {
			sql += "and lower(category_code) in (";
			for(int i = 0; i < categories.length; i++) {
				sql += (i == 0) ? "lower(?)" : ", lower(?)";
				params.add(categories[i]);
			}
			sql += ") ";
		}

		if(statuses != null && statuses.length > 0) {
			sql += "and prod_stat in (";
			for(int i = 0; i < statuses.length; i++) {
				sql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			sql += ") ";
		}

		if(keyword != null && !keyword.equals("")) {
			if("pname".equals(searchType)) {
				sql += "and lower(prod_name) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if("pcode".equals(searchType)) {
				sql += "and to_char(prod_num) like ? ";
				params.add("%" + keyword + "%");
			} else if("brand".equals(searchType)) {
				sql += "and lower(company) like lower(?) ";
				params.add("%" + keyword + "%");
			} else {
				sql += "and (lower(prod_name) like lower(?) or lower(company) like lower(?) or to_char(prod_num) like ?) ";
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
			}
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

	public ArrayList<ProductBean> selectProductPaging(int startRow, int endRow, String[] categories, String[] statuses, String searchType, String keyword) {
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		ArrayList<String> params = new ArrayList<String>();
		String innerSql = "select * from product where 1=1 ";

		if(categories != null && categories.length > 0) {
			innerSql += "and lower(category_code) in (";
			for(int i = 0; i < categories.length; i++) {
				innerSql += (i == 0) ? "lower(?)" : ", lower(?)";
				params.add(categories[i]);
			}
			innerSql += ") ";
		}

		if(statuses != null && statuses.length > 0) {
			innerSql += "and prod_stat in (";
			for(int i = 0; i < statuses.length; i++) {
				innerSql += (i == 0) ? "?" : ", ?";
				params.add(statuses[i]);
			}
			innerSql += ") ";
		}

		if(keyword != null && !keyword.equals("")) {
			if("pname".equals(searchType)) {
				innerSql += "and lower(prod_name) like lower(?) ";
				params.add("%" + keyword + "%");
			} else if("pcode".equals(searchType)) {
				innerSql += "and to_char(prod_num) like ? ";
				params.add("%" + keyword + "%");
			} else if("brand".equals(searchType)) {
				innerSql += "and lower(company) like lower(?) ";
				params.add("%" + keyword + "%");
			} else {
				innerSql += "and (lower(prod_name) like lower(?) or lower(company) like lower(?) or to_char(prod_num) like ?) ";
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
				params.add("%" + keyword + "%");
			}
		}

		innerSql += "order by prod_num desc";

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
				pb.setProd_date(rs.getDate("prod_date") != null ? rs.getDate("prod_date").toString() : "-");
				plist.add(pb);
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
		return plist;
	}
	
	public ProductBean selectProductByNum(int prod_num) {
		ProductBean pb = new ProductBean();
		
		String sql = "select * from product where prod_num = ?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, prod_num);
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				pb.setProd_num(rs.getInt("prod_num"));
				pb.setCategory_code(rs.getString("category_code"));
				pb.setProd_name(rs.getString("prod_name"));
				pb.setCompany(rs.getString("company"));
				pb.setPrice(rs.getInt("price"));
				pb.setStock(rs.getInt("stock"));
				pb.setSpec_detail(rs.getString("spec_detail"));
				pb.setProd_img(rs.getString("prod_img"));
				pb.setProd_stat(rs.getString("prod_stat"));
				pb.setProd_date(String.valueOf(rs.getDate("prod_date")));
			}
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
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
		
		return pb;
		
	}
	
	public int updateProduct(ProductBean pb) {
		int cnt = -1;
		
String sql = "update product set category_code = ? , prod_stat = ? , prod_name = ?, company = ? , price = ? , stock = ? , prod_img = ? where prod_num = ?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, pb.getCategory_code());
			pstmt.setString(2, pb.getProd_stat());
			pstmt.setString(3, pb.getProd_name());
			pstmt.setString(4, pb.getCompany());
			pstmt.setInt(5, pb.getPrice());
			pstmt.setInt(6, pb.getStock());
			pstmt.setString(7, pb.getProd_img());
			
			pstmt.setInt(8, pb.getProd_num());
			
			cnt = pstmt.executeUpdate();
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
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
	
	// ===== [product 브랜치 병합 코드] =====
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
		
		if(order.equals("expensive")) {
			sql += "select * from product order by price desc";
		}else if(order.equals("cheap")) {
			sql += "select * from product order by price asc";
		}else{
			sql += "select * from product order by prod_num desc";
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
		int cnt = -1;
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
	
	public ArrayList<ProductBean> searchProductButton(String keyword) {
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String keywordUpper = keyword.toUpperCase();
		
		String sql = "select * from product where upper(prod_name) like ? or upper(company) like ?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, "%"+keywordUpper+"%");
			pstmt.setString(2, "%"+keywordUpper+"%");
			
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
				if(rs!=null) {
					rs.close();
				}
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
	}
	
	return plist;
	} // 검색창 버튼 눌렀을때
	
	public ArrayList<ProductBean> filterSearchProduct(String cate, String spec, String search) {
		
		
	
		String searchUpper = search.toUpperCase();
		
		String[] specSplit = spec.split("\\|");
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from product where (upper(prod_name) like ? or upper(company) like ?) and category_code=? and spec_detail like ?";
		
		for(int i=0; i<specSplit.length-1; i++) { 
			sql += " and spec_detail like ?";
		}
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, "%"+searchUpper+"%");
			pstmt.setString(2, "%"+searchUpper+"%");
			pstmt.setString(3, cate);
			
			for(int i=0; i<specSplit.length; i++) {
				pstmt.setString(i+4, "%"+ specSplit[i] + "%"); 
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
	} // 상품 필터 검색(검색어까지 추가)

	public ArrayList<ProductBean> sortProductFilter(String sort, String middle, String spec, String search) {
		
		String sql = "";
		
		String searchUpper = search.toUpperCase();
		
		String[] specSplit = spec.split("\\|");
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		// 카테고리 조건을 빼고 시작
		sql += "select * from product where (upper(prod_name) like ? or upper(company) like ? or upper(spec_detail) like ?) ";
		
		//  카테고리가 있을 때만 조건 추가
		if(!middle.isEmpty()) {
			sql += " and category_code=? ";
		}
		
		// [수정] 스펙 조건 (스펙 개수만큼)
		for(int i=0; i<specSplit.length; i++) { 
			sql += " and spec_detail like ? ";
		}
		
		if(sort.equals("expensive")) {
			sql += " order by price desc";
		}else if(sort.equals("cheap")) {
			sql += " order by price asc";
		}else{
			sql += " order by prod_num desc";
		}
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			int idx = 1;   // [수정] ? 번호를 차례대로 셀 변수
			
			pstmt.setString(idx++, "%"+searchUpper+"%");   // 1번
			pstmt.setString(idx++, "%"+searchUpper+"%");   // 2번
			pstmt.setString(idx++, "%"+searchUpper+"%");   
			
			if(!middle.isEmpty()) {
				pstmt.setString(idx++, middle);            // 카테고리 있을 때만 3번
			}
			
			for(int i=0; i<specSplit.length; i++) {
				pstmt.setString(idx++, "%"+ specSplit[i] + "%");   // 그다음 번호부터 스펙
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
		
	} // 상품 필터 검색 후 정렬 (카테고리 없어도 동작)
	
	public ArrayList<ProductBean> selectByCategory(String category) {
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from product where category_code=?";
		
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, category);
			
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
		
		
	} // 카테고리별 상품 조회
	
	public ArrayList<ProductBean> selectMainProduct() {
		
		ArrayList<ProductBean> plist = new ArrayList<ProductBean>();
		
		String sql = "select * from (select * from product order by prod_num desc) where rownum <= 10";
		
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
		
	} // 메인화면에 보여줄 상품
	
	
	
}
