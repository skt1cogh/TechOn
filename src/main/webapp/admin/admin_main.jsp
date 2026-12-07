<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<title>TechOn - 관리자 페이지</title>

<%@ include file="admin_header.jsp" %>




<body>

<div class="admin-container">

    <!-- 우측 메인 영역 -->
    <main class="admin-main">

        <!-- 상단 카테고리 빠른 선택 바 -->
        <div class="sub-select-bar">
            <form action="" method="get" class="sub-select-wrap">
                <span class="sub-select-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="4" y="4" width="16" height="16" rx="2"/>
                        <path d="M9 9h6M9 13h6M9 17h4"/>
                    </svg>
                </span>
                <select name="category">
                    <option value="">전체 카테고리 선택</option>
                    <option value="CPU">CPU</option>
                    <option value="GPU">그래픽카드</option>
                    <option value="RAM">메모리</option>
                    <option value="MAINBOARD">메인보드</option>
                    <option value="SSD">SSD / 저장장치</option>
                    <option value="POWER">파워</option>
                    <option value="CASE">케이스 / 쿨러</option>
                </select>
                <button type="submit" class="sub-select-btn" aria-label="카테고리 이동">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <polyline points="6 9 12 15 18 9"/>
                    </svg>
                </button>
            </form>
        </div>

        <!-- 컨텐츠 본문 -->
        <div class="content-body">

            

            <!-- 제목 & 신규등록 버튼 -->
            <div class="page-header">
                <h1 class="page-title">상품 관리</h1>
                <!-- 상품 등록 폼 페이지로 이동 -->
                <button type="button" class="btn-primary" onclick="location.href='#'">+ 신규등록</button>
            </div>

            <!-- 검색 필터 폼 -->
            <form action="" method="get" class="search-box">
                <div class="search-row">
                    <div class="search-label">검색옵션</div>
                    <div class="checkbox-group">
                        <label class="checkbox-item">
                            <input type="checkbox" name="status" value="ALL" checked> 전체
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" name="status" value="SALE"> 판매중
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" name="status" value="SOLDOUT"> 품절
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" name="status" value="WAIT"> 입고대기
                        </label>
                        <label class="checkbox-item">
                            <input type="checkbox" name="status" value="HIDE"> 숨김
                        </label>
                    </div>
                </div>

                <div class="search-row">
                    <div class="search-label">검색명</div>
                    <div class="search-input-wrap">
                        <select name="searchType" class="search-select">
                            <option value="all">전체</option>
                            <option value="pname">상품명</option>
                            <option value="pcode">상품코드</option>
                            <option value="brand">제조사</option>
                        </select>
                        <input type="text" name="keyword" class="search-input" placeholder="검색어를 입력해주세요.">
                        <button type="submit" class="btn-search">검색</button>
                    </div>
                </div>
            </form>

            <!-- 전체 건수 -->
            <div class="table-info">전체 18건</div>

            <!-- 데이터 테이블 (예시 더미 데이터 — 추후 반복문으로 교체) -->
            <div class="table-card">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th width="6%">번호</th>
                            <th width="8%">상태</th>
                            <th width="10%">카테고리</th>
                            <th width="28%">상품명</th>
                            <th width="10%">제조사</th>
                            <th width="12%">판매가</th>
                            <th width="7%">재고</th>
                            <th width="10%">등록일</th>
                            <th width="9%">상세보기</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>1</td>
                            <td><span class="status-badge status-orange">품절</span></td>
                            <td>CPU</td>
                            <td class="td-left">AMD 라이젠5-5세대 7500F (라파엘)</td>
                            <td>AMD</td>
                            <td>215,000원</td>
                            <td>0개</td>
                            <td>2026.12.07</td>
                            <td>
                                <button type="button" class="btn-detail" onclick="location.href='#'">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                        <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                                    </svg>
                                    상세보기
                                </button>
                            </td>
                        </tr>
                        <tr>
                            <td>2</td>
                            <td><span class="status-badge status-green">판매중</span></td>
                            <td>GPU</td>
                            <td class="td-left">이엠텍 지포스 RTX 4060 Ti STORM X Dual</td>
                            <td>이엠텍</td>
                            <td>568,000원</td>
                            <td>24개</td>
                            <td>2026.12.06</td>
                            <td>
                                <button type="button" class="btn-detail" onclick="location.href='#'">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                        <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                                    </svg>
                                    상세보기
                                </button>
                            </td>
                        </tr>
                        <tr>
                            <td>3</td>
                            <td><span class="status-badge status-blue">입고대기</span></td>
                            <td>POWER</td>
                            <td class="td-left">마이크로닉스 Classic II 풀체인지 700W 80PLUS</td>
                            <td>마이크로닉스</td>
                            <td>82,000원</td>
                            <td>5개</td>
                            <td>2026.12.05</td>
                            <td>
                                <button type="button" class="btn-detail" onclick="location.href='#'">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                        <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                                    </svg>
                                    상세보기
                                </button>
                            </td>
                        </tr>
                    </tbody>
                </table>

                <!-- 페이징 / 더보기 버튼 -->
                <button type="button" class="table-more">&or; 더 보기 (1/12)</button>
            </div>

        </div>
    </main>
</div>

