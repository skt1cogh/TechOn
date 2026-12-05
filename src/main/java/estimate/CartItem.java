package estimate;

// 장바구니에 담긴 상품 한 개
// (Minimall의 ProductBean + totalPrice 역할)
public class CartItem {

	// PRODUCT 테이블에서 가져오는 값
	private int prod_num;          // 상품 번호
	private String category_code;  // 카테고리 (cpu, ram, OPTION ...)
	private String prod_name;      // 상품명
	private String company;        // 제조사
	private int price;             // 단가
	private int stock;             // 재고
	private String prod_img;       // 이미지 파일명
	private String spec_detail;    // 상세 스펙 (예: 소켓:AM5#메모리규격:DDR5)

	// 장바구니에서 쓰는 값
	private int qty;               // 담은 수량
	private int totalPrice;        // 금액 = 단가 * 수량

	public int getProd_num() {
		return prod_num;
	}
	public void setProd_num(int prod_num) {
		this.prod_num = prod_num;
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
	public int getPrice() {
		return price;
	}
	public void setPrice(int price) {
		this.price = price;
	}
	public int getStock() {
		return stock;
	}
	public void setStock(int stock) {
		this.stock = stock;
	}
	public String getProd_img() {
		return prod_img;
	}
	public void setProd_img(String prod_img) {
		this.prod_img = prod_img;
	}
	public String getSpec_detail() {
		return spec_detail;
	}
	public void setSpec_detail(String spec_detail) {
		this.spec_detail = spec_detail;
	}
	public int getQty() {
		return qty;
	}
	public void setQty(int qty) {
		this.qty = qty;
	}
	public int getTotalPrice() {
		return totalPrice;
	}
	public void setTotalPrice(int totalPrice) {
		this.totalPrice = totalPrice;
	}
}
