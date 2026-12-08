package estimate;

// 주문 상품 (ORDERS_ITEM 테이블)
public class OrderItemBean {

	private int oitem_num;
	private int order_num;
	private int prod_num;
	private int qty;
	private int unit_price;

	private String category_code;
	private String prod_name;
	private String company;

	public int getOitem_num() {
		return oitem_num;
	}
	public void setOitem_num(int oitem_num) {
		this.oitem_num = oitem_num;
	}
	public int getOrder_num() {
		return order_num;
	}
	public void setOrder_num(int order_num) {
		this.order_num = order_num;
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
