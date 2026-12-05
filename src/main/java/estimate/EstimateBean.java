package estimate;

import java.sql.Timestamp;

// 견적서 (ESTIMATE 테이블)
public class EstimateBean {

	private int est_num;          // 견적서 번호
	private int mem_num;          // 회원 번호
	private String est_title;     // 견적서 제목
	private int total_price;      // 총 금액
	private Timestamp reg_date;   // 저장일

	public int getEst_num() {
		return est_num;
	}
	public void setEst_num(int est_num) {
		this.est_num = est_num;
	}
	public int getMem_num() {
		return mem_num;
	}
	public void setMem_num(int mem_num) {
		this.mem_num = mem_num;
	}
	public String getEst_title() {
		return est_title;
	}
	public void setEst_title(String est_title) {
		this.est_title = est_title;
	}
	public int getTotal_price() {
		return total_price;
	}
	public void setTotal_price(int total_price) {
		this.total_price = total_price;
	}
	public Timestamp getReg_date() {
		return reg_date;
	}
	public void setReg_date(Timestamp reg_date) {
		this.reg_date = reg_date;
	}
}
