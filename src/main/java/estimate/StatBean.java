package estimate;

// 통계 차트의 막대 한 개 (이름, 값)
public class StatBean {

	private String label;
	private int value;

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
