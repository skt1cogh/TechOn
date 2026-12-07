package estimate;

import java.util.Vector;

// 세션 장바구니 (Minimall의 CartBean과 같은 구조)
// JSP에서 <jsp:useBean id="cart" class="estimate.CartBean" scope="session"/> 로 사용
public class CartBean {

	private Vector<CartItem> clist;

	public CartBean() {
		clist = new Vector<CartItem>();
	}

	// 담기 (prod_num번 상품을 qty개)
	public void addProduct(String prod_num, String qty) {

		int prod_num_new = Integer.parseInt(prod_num);
		int qty_new = Integer.parseInt(qty);

		// 이미 담긴 상품이면 수량만 더하기
		for (int i = 0; i < clist.size(); i++) {
			CartItem item = clist.get(i);
			if (item.getProd_num() == prod_num_new) {
				item.setQty(item.getQty() + qty_new);
				item.setTotalPrice(item.getPrice() * item.getQty());
				return;
			}
		}

		// 새 상품: DB에서 상품 정보를 가져와서 담기
		EstimateDao edao = EstimateDao.getInstance();
		CartItem item = edao.getProduct(prod_num);
		if (item == null) { // 없는 상품 번호
			return;
		}
		item.setQty(qty_new);
		item.setTotalPrice(item.getPrice() * qty_new);
		clist.add(item);

	}//addProduct

	// 장바구니 목록
	public Vector<CartItem> getAllProducts() {
		return clist;
	}//getAllProducts

	// 수량 수정
	public void setEdit(String prod_num, String qty) {
		for (CartItem item : clist) {
			if (item.getProd_num() == Integer.parseInt(prod_num)) {
				item.setQty(Integer.parseInt(qty));
				item.setTotalPrice(item.getPrice() * item.getQty());
				break;
			}
		}
	}//setEdit

	// 한 개 삭제
	public void removeProduct(String prod_num) {
		for (CartItem item : clist) {
			if (item.getProd_num() == Integer.parseInt(prod_num)) {
				clist.remove(item);
				break; // 지운 뒤에는 반드시 for문을 빠져나가야 에러가 안 남
			}
		}
	}//removeProduct

	// 전체 비우기
	public void removeAllProduct() {
		clist.removeAllElements();
	}//removeAllProduct
}
