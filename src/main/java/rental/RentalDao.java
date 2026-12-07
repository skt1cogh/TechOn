package rental;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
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
        if(rdao == null){ rdao = new RentalDao(); }
        return rdao;
    }

    private RentalDao() throws Exception {
        Context initContext = new InitialContext();
        Context envContext = (Context)initContext.lookup("java:comp/env");
        ds = (DataSource)envContext.lookup("jdbc/OracleDB");
    }

    public RentalBean getMember(String mem_id) throws SQLException {
        if(mem_id == null || mem_id.equals("")){ return null; }
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        RentalBean rb = null;
        String sql = "select mem_num, id, name, phone, email, address, role "
                   + "from members where id=?";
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

    public ArrayList<RentalBean> getRentalProductList() throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
        String sql = "select rental_prod_num, category_code, model_name, day_price from rental_product where day_price between 1 and 2147483647 "
                   + "and day_price=trunc(day_price) order by category_code, rental_prod_num";
        try{
            conn = ds.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while(rs.next()){
                RentalBean rb = makeProductBean(rs);
                lists.add(rb);
            }
        }finally{ close(conn, pstmt, rs); }
        return lists;
    }

    private RentalBean makeProductBean(ResultSet rs) throws SQLException {
        RentalBean rb = new RentalBean();
        rb.setRental_prod_num(rs.getInt("rental_prod_num"));
        rb.setCategory_code(rs.getString("category_code"));
        rb.setModel_name(rs.getString("model_name"));
        rb.setDay_price(rs.getInt("day_price"));
        return rb;
    }

    public String getCategoryName(String code){
        if("NOTEBOOK".equals(code)){ return "노트북"; }
        if("DESKTOP".equals(code)){ return "데스크톱"; }
        if("MONITOR".equals(code)){ return "모니터"; }
        if("MOBILE".equals(code)){ return "모바일"; }
        if("APPLIANCE".equals(code) || "ETC".equals(code)){ return "가전 제품"; }
        return code;
    }

    public boolean checkMethod(String value){
        return "방문".equals(value) || "출장".equals(value) || "배송".equals(value);
    }

    public boolean checkStatus(String value){
        return "신청완료".equals(value) || "대여중".equals(value)
            || "반납완료".equals(value) || "취소".equals(value);
    }

    public boolean validText(String value, int max){
        return value != null && !value.trim().equals("") && value.length() <= max;
    }

    public static boolean localAdminEnabled(){
        String serverPath = System.getProperty("catalina.base");
        return serverPath != null && new File(serverPath, "techon-rental-admin.local").isFile();
    }

    public boolean isAdmin(int adminNum, String adminId, boolean localAdmin) throws SQLException {
        if(localAdmin && localAdminEnabled()){ return true; }
        return isAdmin(adminNum,adminId);
    }

    public boolean isAdmin(int adminNum, String adminId) throws SQLException {
        if(adminNum<1 || adminId==null || adminId.equals("")){ return false; }
        Connection conn = null;
        try{
            conn = ds.getConnection();
            return allowed(conn, adminNum, adminId, "ADMIN");
        }finally{ close(conn, null, null); }
    }

    public String getImageExtension(File file, String name) throws IOException {
        if(file == null || !file.isFile() || file.length()<12
            || file.length()>5*1024*1024 || name==null || name.length()>100){
            return "";
        }
        String lower = name.toLowerCase(java.util.Locale.ROOT);
        byte[] data = new byte[12];
        FileInputStream fis = null;
        try{
            fis = new FileInputStream(file);
            for(int i=0;i<data.length;i++){
                int n = fis.read();
                if(n==-1){ return ""; }
                data[i]=(byte)n;
            }
        }finally{
            if(fis!=null){ fis.close(); }
        }
        if((lower.endsWith(".jpg") || lower.endsWith(".jpeg"))
            && (data[0]&255)==255 && (data[1]&255)==216 && (data[2]&255)==255){
            return ".jpg";
        }
        if(lower.endsWith(".png") && (data[0]&255)==137
            && data[1]==80 && data[2]==78 && data[3]==71
            && data[4]==13 && data[5]==10 && data[6]==26 && data[7]==10){
            return ".png";
        }
        if(lower.endsWith(".gif") && data[0]==71 && data[1]==73
            && data[2]==70 && data[3]==56 && (data[4]==55 || data[4]==57)
            && data[5]==97){ return ".gif"; }
        if(lower.endsWith(".webp") && data[0]==82 && data[1]==73
            && data[2]==70 && data[3]==70 && data[8]==87 && data[9]==69
            && data[10]==66 && data[11]==80){ return ".webp"; }
        return "";
    }

    public String getImageName(String directory, int productNum){
        if(directory==null || productNum<1){ return ""; }
        String[] extensions={".jpg", ".png", ".gif", ".webp"};
        File selected=null;
        for(int i=0;i<extensions.length;i++){
            File file=new File(directory,"rental_"+productNum+extensions[i]);
            if(file.isFile() && (selected==null || file.lastModified()>selected.lastModified())){
                selected=file;
            }
        }
        if(selected==null){ return ""; }
        return selected.getName();
    }

    public String getImagePath(String ctx, String directory, int productNum){
        String name=getImageName(directory,productNum);
        if(name.equals("")){ return ""; }
        File image=new File(directory,name);
        return ctx+"/images/rental/"+name+"?v="+image.lastModified();
    }

    public void saveProductPhoto(File file, String directory, int productNum, String extension,
        int adminNum, String adminId) throws IOException, SQLException {
        saveProductPhoto(file,directory,productNum,extension,adminNum,adminId,false);
    }

    public void saveProductPhoto(File file, String directory, int productNum, String extension,
        int adminNum, String adminId, boolean localAdmin) throws IOException, SQLException {
        if(!isAdmin(adminNum,adminId,localAdmin) || file==null || directory==null || productNum<1
            || !(".jpg".equals(extension) || ".png".equals(extension)
                || ".gif".equals(extension) || ".webp".equals(extension))){
            throw new IOException();
        }
        File folder=new File(directory);
        if(!folder.isDirectory() && !folder.mkdirs() && !folder.isDirectory()){
            throw new IOException();
        }
        File destination=new File(folder,"rental_"+productNum+extension);
        Files.move(file.toPath(),destination.toPath(),StandardCopyOption.REPLACE_EXISTING);
        String[] extensions={".jpg", ".png", ".gif", ".webp"};
        for(int i=0;i<extensions.length;i++){
            if(!extension.equals(extensions[i])){
                File oldFile=new File(folder,"rental_"+productNum+extensions[i]);
                if(oldFile.isFile() && !oldFile.delete()){ throw new IOException(); }
            }
        }
    }

    public int parseNumber(String value, int min){
        if(value == null || value.length()==0 || value.length()>10){ return -1; }
        for(int i=0; i<value.length(); i++){
            if(value.charAt(i)<'0' || value.charAt(i)>'9'){ return -1; }
        }
        try{
            int num = Integer.parseInt(value);
            if(num>=min){ return num; }
        }catch(NumberFormatException e){ return -1; }
        return -1;
    }

    private boolean allowed(Connection conn, int mem_num, String mem_id, String role)
        throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = "select mem_num from members where mem_num=? and id=? and role=?";
        try{
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, mem_num);
            pstmt.setString(2, mem_id);
            pstmt.setString(3, role);
            rs = pstmt.executeQuery();
            return rs.next();
        }finally{ close(null, pstmt, rs); }
    }

    private boolean checkDate(String date){
        if(date==null || date.length()!=10){
            return false;
        }
        for(int i=0; i<date.length(); i++){
            char c = date.charAt(i);
            if(i==4 || i==7){
                if(c!='-'){
                    return false;
                }
            }else if(c<'0' || c>'9'){
                return false;
            }
        }
        return true;
    }

    private int getDays(Connection conn, String start, String end) throws SQLException {
        if(!checkDate(start) || !checkDate(end)){
            return 0;
        }
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = "select to_date(?, 'FXYYYY-MM-DD')-to_date(?, 'FXYYYY-MM-DD')+1 days from dual";
        try{
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, end);
            pstmt.setString(2, start);
            rs = pstmt.executeQuery();
            if(rs.next()){ return rs.getInt("days"); }
            return 0;
        }finally{ close(null, pstmt, rs); }
    }

    private RentalBean lockProduct(Connection conn, int prod_num) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try{
            pstmt = conn.prepareStatement("select rental_prod_num,category_code,model_name,day_price from rental_product where rental_prod_num=? for update");
            pstmt.setInt(1, prod_num);
            rs = pstmt.executeQuery();
            if(rs.next()){ return makeProductBean(rs); }
            return null;
        }finally{ close(null, pstmt, rs); }
    }

    public int insertRental(RentalBean rb, String mem_id, int expectedCost) throws SQLException {
        if(rb == null || !checkMethod(rb.getRental_method()) || rb.getRental_prod_num() < 1
            || (rb.getRental_note()!=null && rb.getRental_note().length()>160)){
            return 0;
        }
        Connection conn = null;
        PreparedStatement pstmt = null;
        int cnt = 0;
        try{
            conn = ds.getConnection();
            conn.setAutoCommit(false);
            if(!allowed(conn, rb.getMem_num(), mem_id, "USER")){
                conn.rollback(); return 0;
            }
            RentalBean product = lockProduct(conn, rb.getRental_prod_num());
            if(product == null){ conn.rollback(); return 0; }
            int days = getDays(conn, rb.getStart_date(), rb.getEnd_date());
            if(days < 1){ conn.rollback(); return 0; }
            int price = product.getDay_price();
            if(price < 1 || days > 2147483647 / price){ conn.rollback(); return 0; }
            int total = price * days;
            if(total != expectedCost){ conn.rollback(); return -2; }
            String sql = "insert into rental(rental_num, mem_num, rental_prod_num, rental_note, rental_cost, "
                       + "rental_method, rental_status, start_date, end_date, reg_date) "
                       + "values(seq_rental.nextval,?,?,?,?,?,'신청완료', "
                       + "to_date(?,'FXYYYY-MM-DD'),to_date(?,'FXYYYY-MM-DD'),sysdate)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, rb.getMem_num());
            pstmt.setInt(2, rb.getRental_prod_num());
            pstmt.setString(3, rb.getRental_note());
            pstmt.setInt(4, total);
            pstmt.setString(5, rb.getRental_method());
            pstmt.setString(6, rb.getStart_date());
            pstmt.setString(7, rb.getEnd_date());
            cnt = pstmt.executeUpdate();
            conn.commit();
        }catch(SQLException e){
            if(conn != null){ conn.rollback(); }
            throw e;
        }finally{ close(conn, pstmt, null); }
        return cnt;
    }

    private String listSql(){
        return "select r.*, p.model_name, p.category_code, "
            + "m.name applicant_name, m.phone applicant_phone, "
            + "m.email applicant_email, m.address applicant_address, "
            + "to_char(r.start_date,'YYYY-MM-DD') start_text, "
            + "to_char(r.end_date,'YYYY-MM-DD') end_text, "
            + "to_char(r.reg_date,'YYYY-MM-DD HH24:MI') reg_text "
            + "from rental r join rental_product p on r.rental_prod_num=p.rental_prod_num "
            + "left join members m on r.mem_num=m.mem_num ";
    }

    public ArrayList<RentalBean> getRentalList(int mem_num, String mem_id) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
        try{
            conn = ds.getConnection();
            if(!allowed(conn, mem_num, mem_id, "USER")){ return lists; }
            pstmt = conn.prepareStatement(listSql()+"where r.mem_num=? order by r.rental_num desc");
            pstmt.setInt(1, mem_num);
            rs = pstmt.executeQuery();
            while(rs.next()){ lists.add(makeRentalBean(rs)); }
        }finally{ close(conn, pstmt, rs); }
        return lists;
    }

    public int cancelRental(int rental_num, int mem_num, String mem_id) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try{
            conn = ds.getConnection();
            conn.setAutoCommit(false);
            String sql = "update rental set rental_status='취소' where rental_num=? and mem_num=? "
                + "and rental_status='신청완료' and exists(select 1 from members where mem_num=? and id=? and role='USER')";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, rental_num);
            pstmt.setInt(2, mem_num);
            pstmt.setInt(3, mem_num);
            pstmt.setString(4, mem_id);
            int cnt = pstmt.executeUpdate();
            conn.commit();
            return cnt;
        }catch(SQLException e){
            if(conn != null){ conn.rollback(); }
            throw e;
        }finally{ close(conn, pstmt, null); }
    }

    public ArrayList<RentalBean> getAdminRentalList(int adminNum, String adminId) throws SQLException {
        return getAdminRentalList(adminNum,adminId,false);
    }

    public ArrayList<RentalBean> getAdminRentalList(int adminNum, String adminId, boolean localAdmin) throws SQLException {
        ArrayList<RentalBean> lists = new ArrayList<RentalBean>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try{
            conn = ds.getConnection();
            if(!(localAdmin && localAdminEnabled()) && !allowed(conn,adminNum,adminId,"ADMIN")){ return lists; }
            pstmt = conn.prepareStatement(listSql()+"order by r.rental_num desc");
            rs = pstmt.executeQuery();
            while(rs.next()){ lists.add(makeRentalBean(rs)); }
        }finally{ close(conn, pstmt, rs); }
        return lists;
    }

    public boolean checkTransition(String before, String after){
        return ("신청완료".equals(before) && ("대여중".equals(after) || "취소".equals(after)))
            || ("대여중".equals(before) && ("반납완료".equals(after) || "신청완료".equals(after)))
            || ("반납완료".equals(before) && "대여중".equals(after))
            || ("취소".equals(before) && "신청완료".equals(after));
    }

    public int updateRentalStatus(int rental_num, String before, String after,
        int adminNum, String adminId) throws SQLException {
        return updateRentalStatus(rental_num,before,after,adminNum,adminId,false);
    }

    public int updateRentalStatus(int rental_num, String before, String after,
        int adminNum, String adminId, boolean localAdmin) throws SQLException {
        if(rental_num<1 || !checkTransition(before,after)){ return 0; }
        Connection conn = null;
        PreparedStatement pstmt = null;
        try{
            conn = ds.getConnection();
            conn.setAutoCommit(false);
            if(!(localAdmin && localAdminEnabled()) && !allowed(conn,adminNum,adminId,"ADMIN")){ conn.rollback(); return 0; }
            String sql = "update rental set rental_status=? where rental_num=? and rental_status=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, after);
            pstmt.setInt(2, rental_num);
            pstmt.setString(3, before);
            int cnt = pstmt.executeUpdate();
            conn.commit();
            return cnt;
        }catch(SQLException e){
            if(conn != null){ conn.rollback(); }
            throw e;
        }finally{ close(conn, pstmt, null); }
    }

    public int saveProduct(RentalBean product, int adminNum, String adminId) throws SQLException {
        return saveProduct(product,adminNum,adminId,false);
    }

    public int saveProduct(RentalBean product, int adminNum, String adminId, boolean localAdmin) throws SQLException {
        if(product==null || product.getRental_prod_num()<0
            || !validText(product.getModel_name(),100) || product.getDay_price()<1){ return 0; }
        String category=product.getCategory_code();
        if(!"NOTEBOOK".equals(category) && !"DESKTOP".equals(category)
            && !"MONITOR".equals(category) && !"APPLIANCE".equals(category)){ return 0; }
        Connection conn=null;
        PreparedStatement pstmt=null;
        ResultSet rs=null;
        int number=product.getRental_prod_num();
        try{
            conn=ds.getConnection();
            conn.setAutoCommit(false);
            if(!(localAdmin && localAdminEnabled()) && !allowed(conn,adminNum,adminId,"ADMIN")){ conn.rollback(); return 0; }
            if(number>0){
                pstmt=conn.prepareStatement("update rental_product set category_code=?, model_name=?, day_price=? where rental_prod_num=?");
                pstmt.setString(1,category);
                pstmt.setString(2,product.getModel_name().trim());
                pstmt.setInt(3,product.getDay_price());
                pstmt.setInt(4,number);
            }else{
                pstmt=conn.prepareStatement("select seq_rental_product.nextval from dual");
                rs=pstmt.executeQuery();
                if(!rs.next()){ conn.rollback(); return 0; }
                number=rs.getInt(1);
                rs.close(); rs=null;
                pstmt.close(); pstmt=null;
                pstmt=conn.prepareStatement("insert into rental_product(rental_prod_num,category_code,model_name,day_price) values(?,?,?,?)");
                pstmt.setInt(1,number);
                pstmt.setString(2,category);
                pstmt.setString(3,product.getModel_name().trim());
                pstmt.setInt(4,product.getDay_price());
            }
            if(pstmt.executeUpdate()!=1){ conn.rollback(); return 0; }
            conn.commit();
            return number;
        }catch(SQLException e){
            if(conn!=null){ conn.rollback(); }
            throw e;
        }finally{ close(conn,pstmt,rs); }
    }

    private RentalBean makeRentalBean(ResultSet rs) throws SQLException {
        RentalBean rb = new RentalBean();
        rb.setRental_num(rs.getInt("rental_num"));
        rb.setMem_num(rs.getInt("mem_num"));
        rb.setRental_prod_num(rs.getInt("rental_prod_num"));
        rb.setCategory_code(rs.getString("category_code"));
        rb.setModel_name(rs.getString("model_name"));
        rb.setName(rs.getString("applicant_name"));
        rb.setPhone(rs.getString("applicant_phone"));
        rb.setEmail(rs.getString("applicant_email"));
        rb.setAddress(rs.getString("applicant_address"));
        rb.setRental_note(rs.getString("rental_note"));
        rb.setRental_cost(rs.getInt("rental_cost"));
        rb.setRental_method(rs.getString("rental_method"));
        rb.setRental_status(rs.getString("rental_status"));
        rb.setStart_date(rs.getString("start_text"));
        rb.setEnd_date(rs.getString("end_text"));
        rb.setReg_date(rs.getString("reg_text"));
        return rb;
    }

    public String changeHtml(String value){
        if(value == null){ return ""; }
        value = value.replace("&", "&amp;");
        value = value.replace("<", "&lt;");
        value = value.replace(">", "&gt;");
        value = value.replace("\"", "&quot;");
        value = value.replace("'", "&#39;");
        return value;
    }

    private void close(Connection conn, PreparedStatement pstmt, ResultSet rs) throws SQLException {
        try{ if(rs != null){ rs.close(); } }
        finally{
            try{ if(pstmt != null){ pstmt.close(); } }
            finally{ if(conn != null){ conn.close(); } }
        }
    }
}
