package product;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;


public class SpecConfig {
	
	
	private static final String[] cate_top = {"PC부품", "가전제품", "모바일"}; // 대분류
	
	private static final String[] cate_pc = {"cpu", "mainboard", "ram", "ssd", "hdd", "vga", "power", "monitor", "keyboard", "mouse"}; // 중분류
	private static final String[] cate_home = {"세탁기", "청소기", "냉장고", "전자레인지", "TV", "밥솥"};
	private static final String[] cate_mobile = {};
	
	
	
	
	
	
	
	private static final String[] spec_cpu = {"소켓", "코어", "스레드", "기본클럭", "메모리규격"}; // 소분류
	private static final String[] spec_mainboard = {"소켓","메모리규격","폼팩터", "칩셋", "메모리슬롯"};
	private static final String[] spec_ram = {"메모리규격", "용량", "메모리종류", "클럭"};
	private static final String[] spec_vga = {"칩셋", "권장파워"};
	private static final String[] spec_ssd = {"인터페이스", "용량", "메모리타입"};
	private static final String[] spec_hdd = {"용량", "회전수", "인터페이스"};
	private static final String[] spec_power = {"정격출력", "80plus인증"};
	private static final String[] spec_monitor = {"화면크기", "해상도", "패널종류", "주사율", "입력단자"};
	private static final String[] spec_keyboard = {"연결방식", "키보드형식", "접점방식", "키압"};
	private static final String[] spec_mouse = {"연결방식", "감도", "버튼수", "센서방식"};
	
	
	/* cpu 세부스펙 */
	private static final String[] spec_cpu_socket = {"TR4", "AM4", "AM5", "sWRX8", "sTR5", "LGA1851", "LGA1200", "LGA1151-V2",
										"LGA1151", "FCLGA3647", "FCLGA1200", "LGA4189", "LGA4677", "LGA1700", "기타"}; // cpu 소켓
	
	private static final String[] spec_cpu_core = {"2코어", "4코어", "6코어", "8코어", "10코어", "12코어", "14코어", "16코어", "18코어", "20코어", "24코어", "32코어", "기타"}; // cpu 코어
	
	private static final String[] spec_cpu_thread = {  "4스레드", "6스레드", "8스레드", "12스레드", "14스레드", "16스레드",
		    "20스레드", "24스레드", "28스레드", "32스레드", "기타"}; // cpu 스레드
	
	private static final String[] spec_cpu_clock = {"2.5GHz", "4.4~5.6GHz", "2.0~2.9GHz", "3.0~3.9GHz", "4.0~4.9GHz", "3.8~5.1GHz", "3.0~5.8GHz", "기타"}; // cpu 기본클럭
	
	private static final String[] spec_cpu_memory_type = {"DDR3", "DDR4", "DDR5", "DDR4/DDR5", "기타"}; // cpu 메모리규격
	
	
	/* 메인보드 세부스펙 */
	
	private static final String[] spec_mainboard_socket = {"AM5", "AM4", "sTR5", "SP5", "LGA1851", "LGA1700", "FCLGA1200", "LGA2066", "LGA1151-V2", "LGA1151", "LGA4710", "LGA4677", "LGA4189", "LGA4710-2", "LGA1150", "기타"}; // main 소켓
	
	private static final String[] spec_mainboard_memory_type = {"DDR3", "DDR4", "DDR5", "기타"}; // main 메모리규격
	
	private static final String[] spec_mainboard_form_factor = {"ATX", "M-ATX", "M-iTX", "E-ATX", "CEB", "EEB", "Pico-iTX", "기타"}; // 메인보드 폼팩터
	
	private static final String[] spec_mainboard_chipset = {"AMD_X870E", "AMD_X870", "AMD_B850", "AMD_B840", "AMD_B650E", "AMD_B650", "AMD_A620A", "AMD_A620", "AMD_B550", "AMD_A520", "AMD_WRX90", "AMD_WRX80", "AMD_TRX50",
												"인텔_Z890", "인텔_B860", "인텔_H810", "인텔_Z790", "인텔_B760", "인텔_H610", "인텔_H510", "인텔_H470", "인텔_H310", "인텔_H110", "인텔_H81", "인텔_W890", "인텔_W880", "인텔_W790",
												"인텔_W680", "인텔_C741", "인텔_C621A", "인텔_C621", "인텔_C422", "인텔_Q670E", "인텔_Q470E", "기타"}; // 메인보드 칩셋
	
	private static final String[] spec_mainboard_memory_slot = {"1개", "2개", "4개", "6개", "8개", "기타"}; // 메인보드 슬롯
	
	/* 메모리 세부스펙 */
	
	private static final String[] spec_ram_memory_type = {"DDR3", "DDR4", "DDR5", "DDR5-REGECC", "DDR4-REGECC", "기타"}; // 메모리 규격
	
	private static final String[] spec_ram_capacity = {"8GB", "16GB", "32GB", "48GB", "64GB", "128GB", "기타"}; // 메모리 용량
	
	private static final String[] spec_ram_kind = {"PC용", "노트북용", "서버용", "기타"}; // 메모리 종류
	
	private static final String[] spec_ram_clock = {"6400MHz", "6200MHz", "6000MHz", "5600MHz", "5200MHz", "4800MHz", "4600MHz", "4000MHz", "3600MHz", "3200MHz", "기타"}; // 메모리 클럭
	
	
	/* 그래픽카드 세부스펙 */
	
	private static final String[] spec_vga_chipset = {"RTX5090", "RTX5080", "RTX5070Ti", "RTX5070", "RTX5060Ti", "RTX5060", "RTX5050", "RTX4080SUPER", "RTX4060", "RTX3070Ti", "RTX3070",
											"RTX3060Ti", "RTX3060", "RTX3050", "GTX1660SUPER", "GTX1650", "GTX1050Ti", "RX9070XT", "RX9070", "RX9070GRE", "RX9060XT", "RX9060",
											"RX7600", "RX550", "RX7700XT", "RX6600", "기타"}; // 그래픽카드 칩셋
	
	private static final String[] spec_vga_power = {"1000W", "850W", "800W", "750W", "700W", "650W", "600W", "550W", "500W", "450W", "350W", "300W", "기타"}; // 그래픽카드 권장 파워용량
	
	
	/* SSD 세부스펙 */
	
	private static final String[] spec_ssd_interface = {"M.2NVMe", "SATA(2.5형)", "M.2SATA", "mSATA", "NAS전용", "기타"}; // SSD 인터페이스
	
	private static final String[] spec_ssd_capacity = {"256GB", "512GB", "1TB", "2TB", "4TB", "기타"}; // SSD 용량
	
	private static final String[] spec_ssd_nand_type = {"TLC", "QLC", "MLC", "기타"}; // SSD 메모리 타입
	
	/* HDD 세부스펙 */
	
	private static final String[] spec_hdd_capacity = {"1TB", "2TB", "3TB", "4TB", "5TB", "10TB", "20TB", "기타"}; // HDD 용량
	
	private static final String[] spec_hdd_rpm = {"5400RPM", "5640RPM", "7200RPM", "10000RPM", "5900RPM", "기타"}; // HDD 회전수
	
	private static final String[] spec_hdd_interface = {"SATA3", "SAS", "기타"}; // HDD 인터페이스
	
	/* 파워 세부스펙 */
	
	private static final String[] spec_power_output = {"400W", "500W", "550W", "600W", "650W", "700W", "750W", "800W", "850W", "1000W",
											"1200W", "1600W", "기타"}; // 파워 정격출력
	
	private static final String[] spec_power_80plus = {"STANDARD", "BRONZE", "SILVER", "GOLD", "PLATINUM", "TITANIUM"}; // 파워 80plus인증
	
	/* 모니터 세부스펙 */
	
	private static final String[] spec_monitor_size = { "22인치", "24인치", "27인치", "32인치", "34인치", "49인치"}; // 모니터 화면크기
	
	private static final String[] spec_monitor_resolution = {"1920x1080(FHD)", "2560x1440(QHD)", "3840x2160(4K)", "2560x1080(WFHD)", "3440x1440(WQHD)", "기타"}; // 모니터 해상도
	
	private static final String[] spec_monitor_panel = {"IPS계열", "PLS계열", "VA계열", "TN계열", "광시야각패널", "일반패널", "기타"}; // 모니터 패널종류
	
	private static final String[] spec_monitor_rate = {"60Hz", "75Hz", "100Hz", "120Hz", "144Hz", "165Hz", "170Hz", "180Hz", "240Hz", "280Hz", "360Hz", "기타"}; // 모니터 주사율
	
	private static final String[] spec_monitor_input = {"HDMI", "DP", "D-SUB", "DVI", "USB", "USB-C", "BNC", "5핀", "스피커내장", "USB-A", "기타"}; // 모니터 입력단자
	
	/* 키보드 세부스펙 */
	
	private static final String[] spec_keyboard_wired = {"유선", "무선", "유무선겸용", "블루투스", "3모드", "기타"}; // 키보드 연결방식
	
	private static final String[] spec_keyboard_type = {"멤브레인", "기계식", "무접점", "자석축", "기타"}; // 키보드 형식
	
	private static final String[] spec_keyboard_switch = {"청축", "적축", "갈축", "은축", "백축", "흑축", "황축", "녹축", "저소음적축", "저소음갈축", "저소음백축", "기타"}; // 키보드 접점방식 (기계식일때만)
	
	private static final String[] spec_keyboard_force = {"30g", "35g", "40g", "45g", "50g", "55g", "60g이상", "기타"}; // 키보드 압
	
	
	/* 마우스 세부스펙 */
	
	private static final String[] spec_mouse_wired = {"유선", "무선", "블루투스", "유무선겸용", "기타"}; // 마우스 연결방식
	
	private static final String[] spec_mouse_dpi = {"1600DPI", "3200DPI", "8000DPI", "12000DPI", "16000DPI", "18000DPI", "25600DPI", "26000DPI", "30000DPI", "32000DPI", "36000DPI", "44000DPI", "기타"}; // 마우스 감도
	
	private static final String[] spec_mouse_button = {"2버튼1휠", "3버튼1휠", "4버튼1휠", "5버튼1휠", "6버튼1휠", "12버튼1휠", "2버튼1토글", "15버튼1토글", "31버튼1토글", "6버튼2휠", "8버튼2휠", "기타"}; // 마우스 버튼수
	
	private static final String[] spec_mouse_sensor = {"광센서", "레이저", "기타"};
	
	/*----------------------------------------------------------------------------------------------------------------*/
	
	/* MAP 배열넣기 */
	
	private static final Map<String, String[]> middleMap = new LinkedHashMap<>();  // 대분류 → 중분류
	private static final Map<String, String[]> specMap   = new LinkedHashMap<>();  // 중분류 → 스펙 항목
	private static final Map<String, String[]> valueMap  = new HashMap<>();        // "중분류_항목" → 고를 값
	
	
	static {
		
		middleMap.put("PC부품", cate_pc); // 대분류-중분류 묶기
		middleMap.put("가전제품", cate_home);				
		middleMap.put("모바일", cate_mobile);
		
		/*----------------------------------------------*/
		
		specMap.put("cpu", spec_cpu); // 중분류-소분류 묶기
		specMap.put("mainboard", spec_mainboard);
		specMap.put("ram", spec_ram);
		specMap.put("ssd", spec_ssd);
		specMap.put("hdd", spec_hdd);
		specMap.put("vga", spec_vga);
		specMap.put("power", spec_power);
		specMap.put("monitor", spec_monitor);
		specMap.put("keyboard", spec_keyboard);
		specMap.put("mouse", spec_mouse);
		
		/*-------------------------------------------------*/
		
		// CPU
		valueMap.put("cpu_소켓", spec_cpu_socket); // 소분류-스펙 묶기
		valueMap.put("cpu_코어", spec_cpu_core);
		valueMap.put("cpu_스레드", spec_cpu_thread);
		valueMap.put("cpu_기본클럭", spec_cpu_clock);
		valueMap.put("cpu_메모리규격", spec_cpu_memory_type);
		
		// MAINBOARD
		valueMap.put("mainboard_소켓", spec_mainboard_socket);
		valueMap.put("mainboard_메모리규격", spec_mainboard_memory_type);
		valueMap.put("mainboard_폼팩터", spec_mainboard_form_factor);
		valueMap.put("mainboard_칩셋", spec_mainboard_chipset);
		valueMap.put("mainboard_메모리슬롯", spec_mainboard_memory_slot);
		
		// RAM
		valueMap.put("ram_메모리규격", spec_ram_memory_type);
		valueMap.put("ram_용량", spec_ram_capacity);
		valueMap.put("ram_메모리종류", spec_ram_kind);
		valueMap.put("ram_클럭", spec_ram_clock);
		
		// 그래픽카드
		valueMap.put("vga_칩셋", spec_vga_chipset);
		valueMap.put("vga_권장파워", spec_vga_power);
		
		// SSD
		valueMap.put("ssd_인터페이스", spec_ssd_interface);
		valueMap.put("ssd_용량", spec_ssd_capacity);
		valueMap.put("ssd_메모리타입", spec_ssd_nand_type);
		
		// HDD
		valueMap.put("hdd_용량", spec_hdd_capacity);
		valueMap.put("hdd_회전수", spec_hdd_rpm);
		valueMap.put("hdd_인터페이스", spec_hdd_interface);
		
		// 파워
		valueMap.put("power_정격출력", spec_power_output);
		valueMap.put("power_80plus인증", spec_power_80plus);
		
		// 모니터
		valueMap.put("monitor_화면크기", spec_monitor_size);
		valueMap.put("monitor_해상도", spec_monitor_resolution);
		valueMap.put("monitor_패널종류", spec_monitor_panel);
		valueMap.put("monitor_주사율", spec_monitor_rate);
		valueMap.put("monitor_입력단자", spec_monitor_input);
		
		// 키보드
		valueMap.put("keyboard_연결방식", spec_keyboard_wired);
		valueMap.put("keyboard_형식", spec_keyboard_type);
		valueMap.put("keyboard_접점방식", spec_keyboard_switch);
		valueMap.put("keyboard_키압", spec_keyboard_force);
		
		// 마우스
		valueMap.put("mouse_연결방식", spec_mouse_wired);
		valueMap.put("mouse_감도", spec_mouse_dpi);
		valueMap.put("mouse_버튼수", spec_mouse_button);
		valueMap.put("mouse_센서방식", spec_mouse_sensor);
		
		/*-----------------------------------------------*/
		
	} // static
	
	public static String[] getTop()                           { return cate_top.clone(); }
	public static String[] getMiddle(String top)              { return safe(middleMap.get(top)); }
	public static String[] getSpec(String code)               { return safe(specMap.get(code)); }
	public static String[] getValue(String code, String item) { return safe(valueMap.get(code + "_" + item)); }

	// 없는 열쇠면 null 대신 빈 배열 (for문 에러 방지)
	private static String[] safe(String[] arr) {
	    return arr == null ? new String[0] : arr.clone();
	}
	
	
	
	
	
	
	
	
	
	
}
