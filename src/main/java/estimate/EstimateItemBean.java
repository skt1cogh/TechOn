	package estimate;

// 견적서 품목 (ESTIMATE_ITEM 테이블)
public class EstimateItemBean {

	private int item_num;      // 품목 번호
	private int est_num;       // 견적서 번호
	private int prod_num;      // 상품 번호
	private int qty;           // 수량
	private int unit_price;    // 저장할 때의 단가

	// 화면에 보여줄 상품 정보 (PRODUCT와 join해서 채움)
	private String category_code;
	private String prod_name;
	private String company;

	public int getItem_num() {
		return item_num;
	}
	public void setItem_num(int item_num) {
		this.item_num = item_num;
	}
	public int getEst_num() {
		return est_num;
	}
	public void setEst_num(int est_num) {
		this.est_num = est_num;
	}
	public int getProd_num() {
		return prod_num;
	}
	public void setProd_num(int prod_num) {
		this.prod_num = prod_num;
	}
	public int getQty() {
		return qty;
	}
	public void setQty(int qty) {
		this.qty = qty;
	}
	public int getUnit_price() {
		return unit_price;
	}
	public void setUnit_price(int unit_price) {
		this.unit_price = unit_price;
	}
	public String getCategory_code() {
		return category_code;
	}
	public void setCategory_code(String category_code) {
		this.category_code = category_code;
	}
	public String getProd_name() {
		return prod_name;
	}
	public void setProd_name(String prod_name) {
		this.prod_name = prod_name;
	}
	public String getCompany() {
		return company;
	}
	public void setCompany(String company) {
		this.company = company;
	}
}
