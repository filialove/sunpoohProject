<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <!DOCTYPE html>
        <html>

        <head>
            <meta charset="UTF-8">
            <title>Market Aggregator</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css?v=2">
            <style>
                .market-container {
                    max-width: 1000px;
                    margin: 0 auto;
                    padding: 20px;
                }

                .search-card {
                    background: var(--card-bg);
                    padding: 30px;
                    border-radius: 15px;
                    text-align: center;
                    margin-bottom: 30px;
                    box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
                }

                .input-container {
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    gap: 10px;
                    margin-top: 20px;
                }

                .input-group {
                    display: flex;
                    align-items: center;
                    position: relative;
                    width: 300px;
                    /* Fixed width for centering */
                    margin: 0 auto;
                    /* Visual centering */
                }

                .input-group input {
                    padding: 15px;
                    width: 100%;
                    font-size: 1.1rem;
                    text-align: center;
                }

                .btn-circle {
                    width: 40px;
                    height: 40px;
                    border-radius: 50%;
                    font-size: 1.2rem;
                    padding: 0;
                    line-height: 40px;
                    text-align: center;
                    cursor: pointer;
                }

                .btn-add {
                    background: #4caf50;
                    color: white;
                    border: none;
                }

                .btn-remove {
                    background: #f44336;
                    color: white;
                    border: none;
                    position: absolute;
                    right: -50px;
                    /* Float to the right */
                    top: 50%;
                    transform: translateY(-50%);
                }

                .result-card {
                    background: var(--card-bg);
                    border-radius: 10px;
                    margin-bottom: 10px;
                    padding: 20px;
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    border: 1px solid #2a2a40;
                }

                .result-card.winner {
                    border: 2px solid #e94560;
                    background: linear-gradient(90deg, #16213e 0%, #2a1b2e 100%);
                    box-shadow: 0 0 20px rgba(233, 69, 96, 0.3);
                    transform: scale(1.02);
                    margin-bottom: 20px;
                }

                .server-name {
                    font-size: 1.5rem;
                    font-weight: bold;
                    color: var(--accent-color);
                }

                .stat-badge {
                    background: #0f3460;
                    padding: 5px 15px;
                    border-radius: 20px;
                    font-size: 0.9rem;
                    margin-left: 10px;
                }

                .price-tag {
                    font-size: 1.3rem;
                    color: gold;
                    font-weight: bold;
                }

                /* Server Group Selector */
                .server-group-selector {
                    display: flex;
                    flex-wrap: wrap;
                    gap: 10px;
                    justify-content: center;
                }

                .radio-card input {
                    display: none;
                }

                .radio-card span {
                    padding: 10px 15px;
                    background: #252a41;
                    border: 1px solid #444;
                    border-radius: 20px;
                    cursor: pointer;
                    display: inline-block;
                    transition: all 0.3s;
                    color: #aaa;
                    font-size: 0.9rem;
                }

                .radio-card input:checked+span {
                    background: var(--accent-color);
                    color: white;
                    border-color: var(--accent-color);
                    font-weight: bold;
                    transform: scale(1.05);
                    box-shadow: 0 0 10px rgba(233, 69, 96, 0.5);
                }

                .radio-card span:hover {
                    background: #2f365f;
                }

                /* Result Card Item Styling */
                .owned-label {
                    margin-top: 10px;
                    color: #555;
                    /* Dark gray for white background */
                    font-weight: bold;
                }

                .item-tag {
                    color: #333;
                    /* Dark text for white background */
                    background-color: #f0f0f0;
                    border: 1px solid #ccc;
                    padding: 2px 8px;
                    border-radius: 5px;
                    margin-right: 5px;
                    display: inline-block;
                }

                /* Winner Card Overrides (Dark Background) */
                .result-card.winner .owned-label {
                    color: #aaa;
                    /* Light gray for dark background */
                }

                .result-card.winner .item-tag {
                    color: white;
                    background-color: transparent;
                    border: 1px solid #777;
                }
            </style>
            <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
        </head>

        <body>

            <div class="container market-container">
                <h1>💎 최저가 서버 찾기 💎</h1>

                <div style="text-align: center; margin-bottom: 20px;">
                    <a href="${pageContext.request.contextPath}/">홈으로</a> |
                    <a href="${pageContext.request.contextPath}/admin/check">보스 대시보드</a>
                </div>

                <!-- Search Form -->
                <div class="search-card">
                    <h2>찾으시는 물품을 입력하세요</h2>
                    <form id="searchForm" action="${pageContext.request.contextPath}/market/analyze" method="post">
                        <div id="inputWrapper" class="input-container">
                            <!-- Existing Saved Items or Default -->
                            <c:choose>
                                <c:when test="${not empty seachedItems}">
                                    <c:forEach var="item" items="${seachedItems}" varStatus="status">
                                        <div class="input-group">
                                            <input type="text" name="items" value="${item}"
                                                placeholder="물품명 (예: 마족의 검)">
                                            <c:if test="${!status.first}">
                                                <button type="button" class="btn-circle btn-remove"
                                                    onclick="removeInput(this)">X</button>
                                            </c:if>
                                        </div>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <div class="input-group">
                                        <input type="text" name="items" placeholder="물품명 (예: 마족의 검)">
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div style="margin-top: 15px;">
                            <button type="button" class="btn-circle btn-add" onclick="addInput()">+</button>
                        </div>

                        <div style="margin-top: 20px; text-align: center;">
                            <h3 style="margin-bottom: 10px; font-size: 1rem; color: #aaa;">서버 그룹 선택</h3>
                            <div class="server-group-selector">
                                <label class="radio-card">
                                    <input type="radio" name="serverGroup" value="all" ${serverGroup=='all' ||
                                        serverGroup==null ? 'checked' : '' }>
                                    <span>전체</span>
                                </label>
                                <label class="radio-card">
                                    <input type="radio" name="serverGroup" value="reaper" ${serverGroup=='reaper'
                                        ? 'checked' : '' }>
                                    <span>그림리퍼 / 발록</span>
                                </label>
                                <label class="radio-card">
                                    <input type="radio" name="serverGroup" value="island" ${serverGroup=='island'
                                        ? 'checked' : '' }>
                                    <span>말하는섬 / 윈다우드</span>
                                </label>
                                <label class="radio-card">
                                    <input type="radio" name="serverGroup" value="gludio" ${serverGroup=='gludio'
                                        ? 'checked' : '' }>
                                    <span>글루디오 / 그레시아</span>
                                </label>
                                <label class="radio-card">
                                    <input type="radio" name="serverGroup" value="others" ${serverGroup=='others'
                                        ? 'checked' : '' }>
                                    <span>그 외 (구서버)</span>
                                </label>
                            </div>
                        </div>

                        <br>
                        <button type="submit" class="btn" style="padding: 15px 50px; font-size: 1.2rem;">🔍 최적 서버
                            검색</button>
                    </form>
                </div>

                <!-- Results -->
                <c:if test="${not empty results}">
                    <h2 style="text-align: center; margin-bottom: 30px;">검색 결과 (추천 순위)</h2>

                    <c:forEach var="res" items="${results}" varStatus="status">
                        <div class="result-card ${status.first ? 'winner' : ''}">
                            <div style="flex: 1;">
                                <div class="server-name">
                                    <c:if test="${status.first}"><span style="color:gold;">[추천]</span> </c:if>
                                    ${res.serverName}
                                </div>
                                <div class="owned-label">
                                    보유 물품:
                                    <c:forEach var="item" items="${res.availableItems}">
                                        <span class="item-tag">${item}</span>
                                    </c:forEach>
                                </div>
                            </div>

                            <div style="text-align: right;">
                                <div style="margin-bottom: 5px;">
                                    <span class="stat-badge">매칭: ${res.matchCount}개</span>
                                </div>
                                <div class="price-tag">
                                    총 ${res.totalPrice} 다이아
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:if>
            </div>

            <script>
                function addInput() {
                    const html = `
            <div class="input-group">
                <input type="text" name="items" placeholder="물품명 (예: 마족의 검)">
                <button type="button" class="btn-circle btn-remove" onclick="removeInput(this)">X</button>
            </div>
        `;
                    $('#inputWrapper').append(html);
                }

                function removeInput(btn) {
                    $(btn).closest('.input-group').remove();
                }

                // 엔터키 입력 시 검색 실행
                $(document).on('keydown', 'input[name="items"]', function (e) {
                    if (e.keyCode === 13) {
                        e.preventDefault();
                        $('#searchForm').submit();
                    }
                });
            </script>

        </body>

        </html>