package community;

import java.sql.Date;
import java.math.BigDecimal;

public class MyPageHistoryBean {

    private int est_num;
    private String est_title;
    private BigDecimal total_price;

    private int repair_num;
    private String repair_category;
    private String model_name;
    private String symptom;
    private String repair_method;
    private BigDecimal repair_cost;
    private String diagnosis;
    private String repair_status;

    private int rental_num;
    private String rental_note;
    private BigDecimal rental_cost;
    private String rental_method;
    private String rental_status;

    private Date start_date;
    private Date end_date;
    private Date reg_date;

    public int getEst_num() {
        return est_num;
    }

    public void setEst_num(int est_num) {
        this.est_num = est_num;
    }

    public String getEst_title() {
        return est_title;
    }

    public void setEst_title(String est_title) {
        this.est_title = est_title;
    }

    public BigDecimal getTotal_price() {
        return total_price;
    }

    public void setTotal_price(BigDecimal total_price) {
        this.total_price = total_price;
    }

    public int getRepair_num() {
        return repair_num;
    }

    public void setRepair_num(int repair_num) {
        this.repair_num = repair_num;
    }

    public String getRepair_category() {
        return repair_category;
    }

    public void setRepair_category(String repair_category) {
        this.repair_category = repair_category;
    }

    public String getModel_name() {
        return model_name;
    }

    public void setModel_name(String model_name) {
        this.model_name = model_name;
    }

    public String getSymptom() {
        return symptom;
    }

    public void setSymptom(String symptom) {
        this.symptom = symptom;
    }

    public String getRepair_method() {
        return repair_method;
    }

    public void setRepair_method(String repair_method) {
        this.repair_method = repair_method;
    }

    public BigDecimal getRepair_cost() {
        return repair_cost;
    }

    public void setRepair_cost(BigDecimal repair_cost) {
        this.repair_cost = repair_cost;
    }

    public String getDiagnosis() {
        return diagnosis;
    }

    public void setDiagnosis(String diagnosis) {
        this.diagnosis = diagnosis;
    }

    public String getRepair_status() {
        return repair_status;
    }

    public void setRepair_status(String repair_status) {
        this.repair_status = repair_status;
    }

    public int getRental_num() {
        return rental_num;
    }

    public void setRental_num(int rental_num) {
        this.rental_num = rental_num;
    }

    public String getRental_note() {
        return rental_note;
    }

    public void setRental_note(String rental_note) {
        this.rental_note = rental_note;
    }

    public BigDecimal getRental_cost() {
        return rental_cost;
    }

    public void setRental_cost(BigDecimal rental_cost) {
        this.rental_cost = rental_cost;
    }

    public String getRental_method() {
        return rental_method;
    }

    public void setRental_method(String rental_method) {
        this.rental_method = rental_method;
    }

    public String getRental_status() {
        return rental_status;
    }

    public void setRental_status(String rental_status) {
        this.rental_status = rental_status;
    }

    public Date getStart_date() {
        return start_date;
    }

    public void setStart_date(Date start_date) {
        this.start_date = start_date;
    }

    public Date getEnd_date() {
        return end_date;
    }

    public void setEnd_date(Date end_date) {
        this.end_date = end_date;
    }

    public Date getReg_date() {
        return reg_date;
    }

    public void setReg_date(Date reg_date) {
        this.reg_date = reg_date;
    }
}