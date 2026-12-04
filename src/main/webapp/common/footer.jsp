<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<style>
.footer-wrap {
    width: 100%;
    background-color: #18191c;
    color: #9ca3af;
    font-family: 'Pretendard', 'Noto Sans KR', '맑은 고딕', 'Malgun Gothic', sans-serif;
    font-size: 11px;          /* 12px -> 11px로 축소 */
    line-height: 1.4;         /* 1.8 -> 1.4로 줄간격 축소 */
    padding: 14px 0;          /* 위아래 여백 30px -> 14px로 절반 이하 축소 */
    margin-top: 30px;
    border-top: 1px solid #2d3035;
}
.footer-inner {
    width: 100%;
    padding: 0 20px;   
}
.footer-inner strong {
    color: #e5e7eb;
    font-size: 12px;          /* 14px -> 12px로 축소 */
    margin-right: 6px;
}
.footer-inner b {
    color: #d1d5db;
    font-weight: 600;
}
.footer-inner p {
    margin: 2px 0;            /* 문단 간격 4px -> 2px로 축소 */
}
.footer-divider {
    color: #4b5563;
    margin: 0 6px;
}
.footer-btn {
    display: inline-block;
    margin-left: 6px;
    padding: 0 6px;
    font-size: 10px;
    color: #d1d5db;
    border: 1px solid #4b5563;
    border-radius: 3px;
    text-decoration: none;
}
.footer-btn:hover {
    background-color: #2d3035;
    color: #ffffff;
}
.footer-copy {
    margin-top: 6px !important;
    color: #6b7280;
    font-size: 10px;
}
</style>

<footer class="footer-wrap">
    <div class="footer-inner">
        <p>
            <strong>TechOn (테크온)</strong>
            팀 프로젝트 : 2chProject <span class="footer-divider">|</span>
            주소 : 경기도 성남시 복정로 69 13호관 5층 <span class="footer-divider">|</span>
            E-mail : skt1cogh@gmail.com <span class="footer-divider">|</span>
            개인정보보호책임자 : 관리자
        </p>
        <p>
            <b>[방문상담·수리·대여]</b> 본점 : 경기도 성남시 복정로 69 (평일 09:00 ~ 18:00 / 주말·공휴일 휴무) <span class="footer-divider">|</span>
            <b>[택배 A/S 및 반납]</b> 경기도 성남시 복정로 69 <span class="footer-divider">|</span>
            <b>[고객센터]</b> 1588-0000
            <a href="<%=request.getContextPath()%>/community/community_main.jsp" class="footer-btn">고객문의</a>
        </p>
        <p class="footer-copy">
            Copyright &copy; 2026 TechOn. All Rights Reserved.
        </p>
    </div>
</footer>