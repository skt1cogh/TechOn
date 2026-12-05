package rental;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class RentalDao {

    private static RentalDao rdao;
    private DataSource ds;

    public static RentalDao getInstance() throws Exception {

        if(rdao == null){
            rdao = new RentalDao();
        }

        return rdao;
    }

    private RentalDao() throws Exception {

        Context initContext = new InitialContext();

        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        ds = (DataSource)envContext.lookup("jdbc/OracleDB");
    }

    public RentalBean getMember(String mem_id)
        throws SQLException {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        RentalBean rb = null;

        String sql = "select * from techon_members where id=?";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, mem_id);

            rs = pstmt.executeQuery();

            if(rs.next()){

                rb = new RentalBean();

                rb.setMem_num(rs.getInt("mem_num"));
                rb.setMem_id(rs.getString("id"));
                rb.setName(rs.getString("name"));
                rb.setPhone(rs.getString("phone"));
                rb.setEmail(rs.getString("email"));
                rb.setAddress(rs.getString("address"));
                rb.setRole(rs.getString("role"));
            }

        }finally{

            close(conn, pstmt, rs);
        }

        return rb;
    }

    public ArrayList<RentalBean> getRentalProductList()
        throws SQLException {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<RentalBean> lists =
            new ArrayList<RentalBean>();

        String sql = "select * from rental_product "
                   + "where day_price between 1 and 2147483647 "
                   + "and day_price=trunc(day_price) "
                   + "order by rental_prod_num";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            rs = pstmt.executeQuery();

            while(rs.next()){

                RentalBean rb = makeRentalProductBean(rs);

                lists.add(rb);
            }

        }finally{

            close(conn, pstmt, rs);
        }

        return lists;
    }

    public RentalBean getRentalProduct(int rental_prod_num)
        throws SQLException {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        RentalBean rb = null;

        String sql = "select * from rental_product "
                   + "where rental_prod_num=? "
                   + "and day_price between 1 and 2147483647 "
                   + "and day_price=trunc(day_price)";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, rental_prod_num);

            rs = pstmt.executeQuery();

            if(rs.next()){

                rb = makeRentalProductBean(rs);
            }

        }finally{

            close(conn, pstmt, rs);
        }

        return rb;
    }

    public RentalBean makeRentalProductBean(ResultSet rs)
        throws SQLException {

        RentalBean rb = new RentalBean();

        rb.setRental_prod_num(rs.getInt("rental_prod_num"));
        rb.setCategory_code(rs.getString("category_code"));
        rb.setModel_name(rs.getString("model_name"));
        rb.setDay_price(rs.getInt("day_price"));

        return rb;
    }

    public int getRentalDays(String start_date, String end_date)
        throws SQLException {

        if(start_date == null || end_date == null){
            return -1;
        }

        if(start_date.length() != 10 || end_date.length() != 10){
            return -1;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int days = -1;

        String sql =
              "select to_char(a.s, 'YYYY-MM-DD') as start_text, "
            + "to_char(a.e, 'YYYY-MM-DD') as end_text, "
            + "a.e-a.s+1 as days "
            + "from (select to_date(?, 'YYYY-MM-DD') s, "
            + "to_date(?, 'YYYY-MM-DD') e from dual) a "
            + "where a.e >= a.s";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, start_date);
            pstmt.setString(2, end_date);

            rs = pstmt.executeQuery();

            if(rs.next()){

                if(start_date.equals(rs.getString("start_text"))
                    && end_date.equals(rs.getString("end_text"))){

                    days = rs.getInt("days");
                }
            }

        }finally{

            close(conn, pstmt, rs);
        }

        return days;
    }

    public int insertRental(RentalBean rb)
        throws SQLException {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "insert into rental("
                   + "rental_num, mem_num, rental_prod_num, "
                   + "rental_name, rental_phone, rental_email, "
                   + "rental_address, rental_note, rental_cost, "
                   + "rental_method, rental_status, "
                   + "start_date, end_date, reg_date) "
                   + "values(seq_rental.nextval, ?, ?, ?, ?, ?, "
                   + "?, ?, ?, ?, '신청완료', "
                   + "to_date(?, 'YYYY-MM-DD'), "
                   + "to_date(?, 'YYYY-MM-DD'), sysdate)";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, rb.getMem_num());
            pstmt.setInt(2, rb.getRental_prod_num());
            pstmt.setString(3, rb.getName());
            pstmt.setString(4, rb.getPhone());
            pstmt.setString(5, rb.getEmail());
            pstmt.setString(6, rb.getAddress());
            pstmt.setString(7, rb.getRental_note());
            pstmt.setInt(8, rb.getRental_cost());
            pstmt.setString(9, rb.getRental_method());
            pstmt.setString(10, rb.getStart_date());
            pstmt.setString(11, rb.getEnd_date());

            cnt = pstmt.executeUpdate();

        }finally{

            close(conn, pstmt, null);
        }

        return cnt;
    }

    public ArrayList<RentalBean> getRentalList(int mem_num)
        throws SQLException {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<RentalBean> lists =
            new ArrayList<RentalBean>();

        String sql = "select r.*, p.model_name, p.category_code, "
                   + "to_char(r.start_date, 'YYYY-MM-DD') as start_text, "
                   + "to_char(r.end_date, 'YYYY-MM-DD') as end_text, "
                   + "to_char(r.reg_date, 'YYYY-MM-DD HH24:MI') as reg_text "
                   + "from rental r inner join rental_product p "
                   + "on r.rental_prod_num=p.rental_prod_num "
                   + "where r.mem_num=? "
                   + "order by r.rental_num desc";

        try{

            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, mem_num);

            rs = pstmt.executeQuery();

            while(rs.next()){

                RentalBean rb = new RentalBean();

                rb.setRental_num(rs.getInt("rental_num"));
                rb.setMem_num(rs.getInt("mem_num"));
                rb.setRental_prod_num(rs.getInt("rental_prod_num"));

                rb.setName(rs.getString("rental_name"));
                rb.setPhone(rs.getString("rental_phone"));
                rb.setEmail(rs.getString("rental_email"));
                rb.setAddress(rs.getString("rental_address"));

                rb.setModel_name(rs.getString("model_name"));
                rb.setCategory_code(rs.getString("category_code"));

                rb.setRental_note(rs.getString("rental_note"));
                rb.setRental_cost(rs.getInt("rental_cost"));
                rb.setRental_method(rs.getString("rental_method"));
                rb.setRental_status(rs.getString("rental_status"));

                rb.setStart_date(rs.getString("start_text"));
                rb.setEnd_date(rs.getString("end_text"));
                rb.setReg_date(rs.getString("reg_text"));

                lists.add(rb);
            }

        }finally{

            close(conn, pstmt, rs);
        }

        return lists;
    }

    public String changeHtml(String str){

        if(str == null){
            return "";
        }

        str = str.replace("&", "&amp;");
        str = str.replace("<", "&lt;");
        str = str.replace(">", "&gt;");
        str = str.replace("\"", "&quot;");
        str = str.replace("'", "&#39;");

        return str;
    }

    private void close(Connection conn,
        PreparedStatement pstmt, ResultSet rs)
        throws SQLException {

        try{

            if(rs != null){
                rs.close();
            }

        }finally{

            try{

                if(pstmt != null){
                    pstmt.close();
                }

            }finally{

                if(conn != null){
                    conn.close();
                }
            }
        }
    }
}