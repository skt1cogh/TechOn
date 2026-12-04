package estimate;

// 통계 한 줄 (차트의 막대 1개)
// 예) label = "RTX 5070", value = 12
public class StatBean {

	private String label;   // 이름 (부품명, 카테고리)
	private int value;      // 값 (수량, 금액)

	public String getLabel() {
		return label;
	}
	public void setLabel(String label) {
		this.label = label;
	}
	public int getValue() {
		return value;
	}
	public void setValue(int value) {
		this.value = value;
	}
}
