package product;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;


public class SpecConfig {
	
	
	private static final String[] cate_top = {"PC부품", "가전제품", "모바일"}; // 대분류
	
	private static final String[] cate_pc = {"cpu", "mainboard", "ram", "ssd", "hdd", "gpu", "power", "monitor", "keyboard", "mouse"}; // 중분류
	private static final String[] cate_home = {"washer", "vacuum", "fridge", "microwave", "tv", "ricecooker"};
	private static final String[] cate_mobile = {"phone","tablet","smartwatch","laptop","earbuds"};
	
	
	// PC부품
		
	private static final String[] spec_cpu = {"소켓", "코어", "스레드", "기본클럭", "메모리규격"}; // 소분류
	private static final String[] spec_mainboard = {"소켓","메모리규격","폼팩터", "칩셋", "메모리슬롯"};
	private static final String[] spec_ram = {"메모리규격", "용량", "메모리종류", "클럭"};
	private static final String[] spec_gpu = {"칩셋", "권장파워"};
	private static final String[] spec_ssd = {"인터페이스", "용량", "메모리타입"};
	private static final String[] spec_hdd = {"용량", "회전수", "인터페이스"};
	private static final String[] spec_power = {"정격출력", "80plus인증"};
	private static final String[] spec_monitor = {"화면크기", "해상도", "패널종류", "주사율", "입력단자"};
	private static final String[] spec_keyboard = {"연결방식", "키보드형식", "접점방식", "키압"};
	private static final String[] spec_mouse = {"연결방식", "감도", "버튼수", "센서방식"};
	private static final String[] spec_phone = {"운영체제", "화면크기", "저장용량", "메모리", "통신규격"};
	private static final String[] spec_tablet = {"운영체제", "화면크기", "저장용량", "통신방식", "펜지원"};
	private static final String[] spec_smartwatch = {"운영체제", "화면크기", "통신방식", "방수등급"};
	private static final String[] spec_laptop = {"운영체제", "화면크기", "CPU종류", "메모리", "저장용량"};
	private static final String[] spec_earbuds = {"형태", "연결방식", "노이즈캔슬링", "방수등급"};
	
	
	// 가전
	
	private static final String[] spec_washer = {"종류","세탁용량","건조기능", "에너지효율등급"}; // 소분류
	private static final String[] spec_vacuum = {"종류", "흡입력", "무게"};
	private static final String[] spec_fridge = {"종류","도어수", "용량", "에너지효율등급"};
	private static final String[] spec_microwave = {"종류", "용량", "출력"};
	private static final String[] spec_tv = {"화면크기", "패널종류", "해상도", "주사율"};
	private static final String[] spec_ricecooker = {"용량", "가열방식"};
	
	/* 노트북 세부스펙 */
	private static final String[] spec_laptop_os = {"윈도우11", "macOS", "미포함(프리도스)", "크롬OS", "유닉스","기타"}; // 운영체제
	private static final String[] spec_laptop_size = {"13인치이하", "14인치", "15인치", "16인치", "17인치이상", "기타"}; // 화면크기
	private static final String[] spec_laptop_cpu = {"인텔코어울트라", "인텔코어i시리즈", "AMD라이젠", "애플실리콘(M시리즈)", "스냅드래곤", "기타"}; // CPU종류
	private static final String[] spec_laptop_ram = {"8GB", "16GB", "24GB", "32GB", "64GB이상", "기타"}; // 메모리
	private static final String[] spec_laptop_storage = {"256GB", "512GB", "1TB", "2TB이상", "기타"}; // 저장용량
	
	/* 이어폰/헤드폰 세부스펙 */
	private static final String[] spec_earbuds_type = {"커널형", "오픈형", "헤드폰(오버이어)", "골전도", "기타"}; // 형태
	private static final String[] spec_earbuds_connect = {"블루투스(무선)", "유선(3.5mm)", "유선(USB-C)", "유무선겸용", "기타"}; // 연결방식
	private static final String[] spec_earbuds_anc = {"ANC지원", "미지원", "기타"}; // 노이즈캔슬링
	private static final String[] spec_earbuds_water = {"IPX4", "IPX5", "IPX7", "IP54", "IP57", "IP68", "미지원", "기타"}; // 방수등급
	
	/* 스마트워치 세부스펙 */
	private static final String[] spec_smartwatch_os = {"WearOS", "watchOS", "자체OS", "기타"}; // 운영체제
	private static final String[] spec_smartwatch_size = {"40mm이하", "41~44mm", "45~47mm", "48mm이상", "기타"}; // 화면크기
	private static final String[] spec_smartwatch_network = {"블루투스(Wi-Fi)", "LTE(셀룰러)", "기타"}; // 통신방식
	private static final String[] spec_smartwatch_water = {"5ATM", "10ATM", "IP68", "생활방수", "기타"}; // 방수등급
	
	/* 태블릿 세부스펙 */
	private static final String[] spec_tablet_os = {"안드로이드", "iPadOS", "윈도우", "기타"}; // 운영체제
	private static final String[] spec_tablet_size = {"9인치이하", "10~11인치", "12~13인치", "14인치이상", "기타"}; // 화면크기
	private static final String[] spec_tablet_storage = {"64GB", "128GB", "256GB", "512GB", "1TB이상", "기타"}; // 저장용량
	private static final String[] spec_tablet_network = {"Wi-Fi", "Wi-Fi+5G", "Wi-Fi+LTE", "기타"}; // 통신방식
	private static final String[] spec_tablet_pen = {"전용펜포함", "전용펜별매", "미지원", "기타"}; // 펜지원
	
	/* 스마트폰 세부스펙 */
	private static final String[] spec_phone_os = {"안드로이드", "iOS", "기타"}; // 운영체제
	private static final String[] spec_phone_size = {"6.1인치이하", "6.2~6.5인치", "6.6~6.9인치", "7인치이상(폴더블)", "기타"}; // 화면크기
	private static final String[] spec_phone_storage = {"128GB", "256GB", "512GB", "1TB", "2TB", "기타"}; // 저장용량
	private static final String[] spec_phone_ram = {"6GB", "8GB", "12GB", "16GB", "기타"}; // 메모리
	private static final String[] spec_phone_network = {"5G", "LTE", "기타"}; // 통신규격
	
	/* 세탁기 세부스펙 */
	private static final String[] spec_washer_type = {"드럼", "통돌이", "트윈워시", "미니", "기타"}; // 종류
	private static final String[] spec_washer_capacity = {"5kg미만", "6~10kg", "11~15kg", "16~20kg", "21kg이상", "기타"}; // 세탁용량
	private static final String[] spec_washer_dry = {"없음", "건조겸용", "올인원", "기타"}; // 건조기능
	private static final String[] spec_washer_energy = {"1등급", "2등급", "3등급", "4등급", "기타"}; // 소비효율등급
	
	/* 청소기 세부스펙 */
	private static final String[] spec_vacuum_type = {"무선스틱", "유선", "로봇", "기타"}; // 종류
	private static final String[] spec_vacuum_suction = {"100w이하", "100~200w", "200~300w", "300w이상", "기타"}; // 흡입력
	private static final String[] spec_vacuum_weight = {"2kg이하", "2~5kg", "5kg이상", "기타"}; // 무게
	
	/* 냉장고 세부스펙 */
	private static final String[] spec_fridge_type = {"일반냉장고", "양문형냉장고", "김치냉장고", "냉동고", "기타"}; // 종류
	private static final String[] spec_fridge_door = {"1도어", "2도어", "3도어", "4도어이상", "기타"}; // 도어수
	private static final String[] spec_fridge_capacity = {"300l이하", "300~500l", "500~700l", "700l이상", "기타"}; // 용량
	private static final String[] spec_fridge_energy = {"1등급", "2등급", "3등급", "4등급", "기타"}; // 소비효율등급
	
	/* 전자레인지 세부스펙 */
	private static final String[] spec_microwave_type = {"전자레인지", "광파오븐", "에어프라이어겸용", "스팀오븐", "기타"}; // 종류
	private static final String[] spec_microwave_capacity = {"20l이하", "20~30l", "30l이상", "기타"}; // 용량
	private static final String[] spec_microwave_output = {"700w", "800w", "1000w", "1200w이상", "기타"}; // 출력
	
	/* tv세부스펙 */
	private static final String[] spec_tv_size = {"39인치이하", "43인치", "50인치", "55인치", "65인치", "75인치", "85인치이상", "기타"}; // 화면크기
	private static final String[] spec_tv_panel = {"LED", "OLED", "QLED", "QNED", "기타"}; // 패널종류
	private static final String[] spec_tv_resolution = {"QHD", "HD", "FHD", "4k", "8k", "기타"}; // 해상도
	private static final String[] spec_tv_rate = {"60Hz", "120Hz", "144Hz이상", "기타"}; // 주사율
	
	/* 밥솥 세부스펙 */
	private static final String[] spec_ricecooker_capacity = {"미니", "6인용", "10인용", "14인용이상", "기타"};
	private static final String[] spec_ricecooker_type = {"IH압력", "비압력", "열판압력", "멀티밥솥", "기타"};
	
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
	
	private static final String[] spec_gpu_chipset = {"RTX5090", "RTX5080", "RTX5070Ti", "RTX5070", "RTX5060Ti", "RTX5060", "RTX5050", "RTX4080SUPER", "RTX4060", "RTX3070Ti", "RTX3070",
											"RTX3060Ti", "RTX3060", "RTX3050", "GTX1660SUPER", "GTX1650", "GTX1050Ti", "RX9070XT", "RX9070", "RX9070GRE", "RX9060XT", "RX9060",
											"RX7600", "RX550", "RX7700XT", "RX6600", "기타"}; // 그래픽카드 칩셋
	
	private static final String[] spec_gpu_power = {"1000W", "850W", "800W", "750W", "700W", "650W", "600W", "550W", "500W", "450W", "350W", "300W", "기타"}; // 그래픽카드 권장 파워용량
	
	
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
		specMap.put("gpu", spec_gpu);
		specMap.put("power", spec_power);
		specMap.put("monitor", spec_monitor);
		specMap.put("keyboard", spec_keyboard);
		specMap.put("mouse", spec_mouse);
		specMap.put("washer", spec_washer);
		specMap.put("vacuum", spec_vacuum);
		specMap.put("fridge", spec_fridge);
		specMap.put("microwave", spec_microwave);
		specMap.put("tv", spec_tv);
		specMap.put("ricecooker", spec_ricecooker);
		specMap.put("phone", spec_phone);
		specMap.put("tablet", spec_tablet);
		specMap.put("smartwatch", spec_smartwatch);
		specMap.put("earbuds", spec_earbuds);
		specMap.put("laptop", spec_laptop);
		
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
		valueMap.put("gpu_칩셋", spec_gpu_chipset);
		valueMap.put("gpu_권장파워", spec_gpu_power);
		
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
		valueMap.put("keyboard_키보드형식", spec_keyboard_type);
		valueMap.put("keyboard_접점방식", spec_keyboard_switch);
		valueMap.put("keyboard_키압", spec_keyboard_force);
		
		// 마우스
		valueMap.put("mouse_연결방식", spec_mouse_wired);
		valueMap.put("mouse_감도", spec_mouse_dpi);
		valueMap.put("mouse_버튼수", spec_mouse_button);
		valueMap.put("mouse_센서방식", spec_mouse_sensor);
		
		// 세탁기
		valueMap.put("washer_종류", spec_washer_type);
		valueMap.put("washer_세탁용량", spec_washer_capacity);
		valueMap.put("washer_건조기능", spec_washer_dry);
		valueMap.put("washer_에너지효율등급", spec_washer_energy);
		
		
		// 청소기
		valueMap.put("vacuum_종류", spec_vacuum_type);
		valueMap.put("vacuum_흡입력", spec_vacuum_suction);
		valueMap.put("vacuum_무게", spec_vacuum_weight);
		
		// 냉장고
		valueMap.put("fridge_종류", spec_fridge_type);
		valueMap.put("fridge_도어수", spec_fridge_door);
		valueMap.put("fridge_용량", spec_fridge_capacity); 
		valueMap.put("fridge_에너지효율등급", spec_fridge_energy);
		
		// 전자레인지
		valueMap.put("microwave_종류", spec_microwave_type);
		valueMap.put("microwave_용량", spec_microwave_capacity);
		valueMap.put("microwave_출력", spec_microwave_output);  
		
		// TV
		valueMap.put("tv_화면크기", spec_tv_size);
		valueMap.put("tv_패널종류", spec_tv_panel);
		valueMap.put("tv_해상도", spec_tv_resolution);
		valueMap.put("tv_주사율", spec_tv_rate);
		
		// 밥솥
		valueMap.put("ricecooker_용량", spec_ricecooker_capacity);
		valueMap.put("ricecooker_가열방식", spec_ricecooker_type);
		
		// 스마트폰
		valueMap.put("phone_운영체제", spec_phone_os);
		valueMap.put("phone_화면크기", spec_phone_size);
		valueMap.put("phone_저장용량", spec_phone_storage);
		valueMap.put("phone_메모리", spec_phone_ram);
		valueMap.put("phone_통신규격", spec_phone_network);
		
		// 태블릿
		valueMap.put("tablet_운영체제", spec_tablet_os);
		valueMap.put("tablet_화면크기", spec_tablet_size);
		valueMap.put("tablet_저장용량", spec_tablet_storage);
		valueMap.put("tablet_통신방식", spec_tablet_network);
		valueMap.put("tablet_펜지원", spec_tablet_pen);
		
		// 스마트워치
		valueMap.put("smartwatch_운영체제", spec_smartwatch_os);
		valueMap.put("smartwatch_화면크기", spec_smartwatch_size);
		valueMap.put("smartwatch_통신방식", spec_smartwatch_network);
		valueMap.put("smartwatch_방수등급", spec_smartwatch_water);
		
		// 노트북
		valueMap.put("laptop_운영체제", spec_laptop_os);
		valueMap.put("laptop_화면크기", spec_laptop_size);
		valueMap.put("laptop_CPU종류", spec_laptop_cpu);
		valueMap.put("laptop_메모리", spec_laptop_ram);
		valueMap.put("laptop_저장용량", spec_laptop_storage);
		
		// 이어폰/헤드폰
		valueMap.put("earbuds_형태", spec_earbuds_type);
		valueMap.put("earbuds_연결방식", spec_earbuds_connect);
		valueMap.put("earbuds_노이즈캔슬링", spec_earbuds_anc);
		valueMap.put("earbuds_방수등급", spec_earbuds_water);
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
