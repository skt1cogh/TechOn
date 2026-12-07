package estimate;

import java.util.Vector;

import product.ProductBean;
import product.ProductDao;

// 세션 장바구니
public class CartBean {

	private Vector<CartItem> clist;

	public CartBean() {
		clist = new Vector<CartItem>();
	}

	// 장바구니 담기 (같은 상품이면 수량만 더하기)
	public void addProduct(String prod_num, String qty) {

		int prod_num_new = Integer.parseInt(prod_num);
		int qty_new = Integer.parseInt(qty);

		for (int i = 0; i < clist.size(); i++) {
			CartItem item = clist.get(i);
			if (item.getProd_num() == prod_num_new) {
				item.setQty(item.getQty() + qty_new);
				item.setTotalPrice(item.getPrice() * item.getQty());
				return;
			}
		}

		ProductDao pdao = ProductDao.getInstance();
		ProductBean pb = pdao.selectByNum(prod_num_new);
		if (pb == null) {
			return;
		}

		CartItem item = new CartItem();
		item.setProd_num(pb.getProd_num());
		item.setCategory_code(pb.getCategory_code());
		item.setProd_name(pb.getProd_name());
		item.setCompany(pb.getCompany());
		item.setPrice(pb.getPrice());
		item.setStock(pb.getStock());
		item.setProd_img(pb.getProd_img());
		item.setSpec_detail(pb.getSpec_detail());
		item.setQty(qty_new);
		item.setTotalPrice(item.getPrice() * qty_new);
		clist.add(item);

	}

	// 장바구니 목록
	public Vector<CartItem> getAllProducts() {
		return clist;
	}

	// 수량 수정
	public void setEdit(String prod_num, String qty) {
		for (CartItem item : clist) {
			if (item.getProd_num() == Integer.parseInt(prod_num)) {
				item.setQty(Integer.parseInt(qty));
				item.setTotalPrice(item.getPrice() * item.getQty());
				break;
			}
		}
	}

	// 상품 하나 삭제
	public void removeProduct(String prod_num) {
		for (CartItem item : clist) {
			if (item.getProd_num() == Integer.parseInt(prod_num)) {
				clist.remove(item);
				break;
			}
		}
	}

	// 전체 비우기
	public void removeAllProduct() {
		clist.removeAllElements();
	}

}
