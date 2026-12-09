package community;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class MyPageHistoryDao {

    private static final MyPageHistoryDao dao =
        new MyPageHistoryDao();

    private MyPageHistoryDao() {
    }

    public static MyPageHistoryDao getInstance() {
        return dao;
    }

    // DB 연결
    private Connection getConnection() throws Exception {

        Context initContext = new InitialContext();

        Context envContext =
            (Context)initContext.lookup("java:comp/env");

        DataSource ds =
            (DataSource)envContext.lookup("jdbc/OracleDB");

        return ds.getConnection();
    }

    // 나의 견적 조회
    public ArrayList<MyPageHistoryBean> getMyEstimates(int mem_num) {

        ArrayList<MyPageHistoryBean> lists =
            new ArrayList<MyPageHistoryBean>();

        String sql = "select * from estimate "
                   + "where mem_num=? "
                   + "order by est_num desc";

        try(Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql)){

            pstmt.setInt(1, mem_num);

            try(ResultSet rs = pstmt.executeQuery()){

                while(rs.next()){

                    MyPageHistoryBean mb =
                        new MyPageHistoryBean();

                    mb.setEst_num(rs.getInt("est_num"));
                    mb.setEst_title(rs.getString("est_title"));
                    mb.setTotal_price(rs.getBigDecimal("total_price"));
                    mb.setReg_date(rs.getDate("reg_date"));

                    lists.add(mb);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException(
                "견적 내역 조회 실패", e);
        }

        return lists;
    }

    // 나의 수리 신청 내역 조회
    public ArrayList<MyPageHistoryBean> getMyRepairs(int mem_num) {

        ArrayList<MyPageHistoryBean> lists =
            new ArrayList<MyPageHistoryBean>();

        String sql = "select * from repair "
                   + "where mem_num=? "
                   + "order by repair_num desc";

        try(Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql)){

            pstmt.setInt(1, mem_num);

            try(ResultSet rs = pstmt.executeQuery()){

                while(rs.next()){

                    MyPageHistoryBean mb =
                        new MyPageHistoryBean();

                    mb.setRepair_num(rs.getInt("repair_num"));
                    mb.setRepair_category(rs.getString("repair_category"));
                    mb.setModel_name(rs.getString("model_name"));
                    mb.setSymptom(rs.getString("symptom"));
                    mb.setRepair_method(rs.getString("repair_method"));
                    mb.setRepair_cost(rs.getBigDecimal("repair_cost"));
                    mb.setDiagnosis(rs.getString("diagnosis"));
                    mb.setRepair_status(rs.getString("repair_status"));
                    mb.setReg_date(rs.getDate("reg_date"));

                    lists.add(mb);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException(
                "수리 내역 조회 실패", e);
        }

        return lists;
    }

    // 나의 대여 신청 내역 조회
    public ArrayList<MyPageHistoryBean> getMyRentals(int mem_num) {

        ArrayList<MyPageHistoryBean> lists =
            new ArrayList<MyPageHistoryBean>();

        String sql = "select r.*, p.model_name "
                   + "from rental r "
                   + "join rental_product p "
                   + "on r.rental_prod_num=p.rental_prod_num "
                   + "where r.mem_num=? "
                   + "order by r.rental_num desc";

        try(Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql)){

            pstmt.setInt(1, mem_num);

            try(ResultSet rs = pstmt.executeQuery()){

                while(rs.next()){

                    MyPageHistoryBean mb =
                        new MyPageHistoryBean();

                    mb.setRental_num(rs.getInt("rental_num"));
                    mb.setModel_name(rs.getString("model_name"));
                    mb.setRental_note(rs.getString("rental_note"));
                    mb.setRental_cost(rs.getBigDecimal("rental_cost"));
                    mb.setRental_method(rs.getString("rental_method"));
                    mb.setRental_status(rs.getString("rental_status"));
                    mb.setStart_date(rs.getDate("start_date"));
                    mb.setEnd_date(rs.getDate("end_date"));
                    mb.setReg_date(rs.getDate("reg_date"));

                    lists.add(mb);
                }
            }

        }catch(Exception e){

            throw new IllegalStateException(
                "대여 내역 조회 실패", e);
        }

        return lists;
    }
}