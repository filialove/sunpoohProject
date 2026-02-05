<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
            <!DOCTYPE html>
            <html>

            <head>
                <meta charset="UTF-8">
                <title>Attendance Logs</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
                <style>
                    /* Global Reset to ensure sticky works properly */
                    html,
                    body {
                        height: 100%;
                        margin: 0;
                        padding: 0;
                        overflow: hidden !important;
                        /* Force no body scroll */
                        background-color: var(--bg-color);
                        background-image: none !important;
                        /* Force Remove Image */
                        /* Match theme */
                    }

                    .log-container {
                        width: 98%;
                        height: 96vh;
                        /* Leave some space for margins */
                        margin: 2vh auto;
                        background: var(--card-bg);
                        padding: 20px;
                        /* Restored Padding */
                        box-sizing: border-box;
                        border-radius: 10px;
                        box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
                        display: flex;
                        flex-direction: column;
                        position: relative;
                    }

                    .header-area {
                        flex: 0 0 auto;
                        display: flex;
                        justify-content: space-between;
                        align-items: center;
                        margin-bottom: 10px;
                    }

                    .matrix-wrapper {
                        flex: 1;
                        /* Fill remaining vertical space */
                        overflow: auto;
                        /* SCROLL HERE */
                        position: relative;
                        background: #fff;
                        border: 1px solid #ddd;
                        width: 100%;
                    }

                    table {
                        border-collapse: separate;
                        border-spacing: 0;
                        width: max-content;
                    }

                    th,
                    td {
                        padding: 0 8px;
                        /* Compact */
                        text-align: center;
                        border-bottom: 1px solid #eee;
                        border-right: 1px solid #eee;
                        font-size: 0.85rem;
                        height: 38px;
                        vertical-align: middle;
                        box-sizing: border-box;
                    }

                    /* --- Sticky Headers (Top) --- */
                    thead th {
                        position: sticky;
                        top: 0;
                        background: #FEF9E7;
                        z-index: 2000;
                        color: #000;
                        font-weight: 800;
                        border-bottom: 3px solid #000000;
                        /* Thick Border */
                        box-shadow: 0 1px 0px rgba(0, 0, 0, 0.1);
                    }

                    /* --- Sticky Columns (Left) --- */

                    /* 1. Class Column */
                    .sticky-col-1 {
                        position: sticky;
                        left: 0;
                        width: 60px;
                        min-width: 60px;
                        max-width: 60px;
                        background: #FFFFFF;
                        z-index: 2050;
                        border-right: 1px solid #ddd;
                        font-weight: bold;
                        vertical-align: top !important;
                        /* Top align for visibility */
                        padding-top: 12px;
                    }

                    /* 2. Name Column */
                    .sticky-col-2 {
                        position: sticky;
                        left: 60px;
                        width: 140px;
                        min-width: 140px;
                        max-width: 140px;
                        background: #FFFFFF;
                        z-index: 2050;
                        border-right: 2px solid var(--accent-color);
                        text-align: left;
                        padding-left: 10px;
                    }

                    /* Intersection Top-Left */
                    thead th.sticky-col-1,
                    thead th.sticky-col-2 {
                        z-index: 3000 !important;
                        /* Topmost */
                        background: #FEF9E7;
                        top: 0;
                        left: 0;
                    }

                    /* Thick Border between classes */
                    tr.class-end td {
                        border-bottom: 3px solid #000000 !important;
                    }

                    /* Apply Thick Border to the RowSpan Cell specifically */
                    td.class-group-cell {
                        border-bottom: 3px solid #000000 !important;
                    }

                    /* Styling */
                    .attended {
                        color: var(--success-color);
                        font-weight: 900;
                        font-size: 1.1rem;
                    }

                    .no-attend {
                        color: #eee;
                    }

                    .cls-Prince {
                        color: #C0392B;
                    }

                    .cls-Knight {
                        color: #2980B9;
                    }

                    .cls-Wizard {
                        color: #D35400;
                    }

                    .cls-Elf {
                        color: #27AE60;
                    }

                    .cls-Other {
                        color: #777;
                    }

                    <style>
                    /* Existing styles... */

                    /* Edit Mode Styles */
                    .edit-mode .matrix-wrapper table td {
                        cursor: pointer;
                    }

                    .edit-mode .matrix-wrapper table td:hover {
                        background-color: #f0f0f0;
                    }

                    .btn-edit-toggle {
                        padding: 5px 15px;
                        font-size: 0.9rem;
                        background-color: #95a5a6;
                        color: white;
                        border: none;
                        border-radius: 5px;
                        cursor: pointer;
                        margin-left: 10px;
                    }

                    .btn-edit-toggle.active {
                        background-color: #e74c3c;
                        font-weight: bold;
                    }
                </style>
            </head>

            <body>

                <div class="log-container">
                    <div class="header-area">
                        <div style="display:flex; align-items:center;">
                            <h2 style="margin:0; font-size:1.5rem;">📊 출석부</h2>
                            <button id="editToggleBtn" class="btn-edit-toggle" onclick="toggleEditMode()">수정모드
                                켜기</button>
                        </div>
                        <div style="font-size:0.8rem; color:#666;">
                            <!-- Info -->
                        </div>
                        <a href="${pageContext.request.contextPath}/admin/check" class="btn"
                            style="padding:5px 15px; font-size:0.9rem;">뒤로가기</a>
                    </div>

                    <div class="matrix-wrapper">
                        <table id="logsTable">
                            <thead>
                                <tr>
                                    <th class="sticky-col-1">구분</th>
                                    <th class="sticky-col-2">이름 (참여)</th>
                                    <c:forEach var="key" items="${sortedKeys}">
                                        <th>
                                            <div style="font-size:0.75em; color:#555;">${columnInfoMap[key][0]}</div>
                                            <div style="color:#D35400; font-size:0.85em; font-weight:bold;">
                                                ${columnInfoMap[key][1]}</div>
                                        </th>
                                    </c:forEach>
                                </tr>
                            </thead>
                            <tbody>
                                <c:set var="lastClass" value="" />
                                <c:forEach var="member" items="${members}" varStatus="status">

                                    <c:set var="isClassEnd" value="${classEndMap[status.index]}" />

                                    <tr class="${isClassEnd ? 'class-end' : ''}">

                                        <%-- Col 1: Class (RowSpan Logic) --%>
                                            <c:if test="${member.characterClass != lastClass}">
                                                <td class="sticky-col-1 class-group-cell"
                                                    rowspan="${classCounts[member.characterClass]}">
                                                    <c:choose>
                                                        <c:when test="${member.characterClass == '군주'}"><span
                                                                class="cls-Prince">군주</span></c:when>
                                                        <c:when test="${member.characterClass == '기사'}"><span
                                                                class="cls-Knight">기사</span></c:when>
                                                        <c:when test="${member.characterClass == '요정'}"><span
                                                                class="cls-Elf">요정</span></c:when>
                                                        <c:when test="${member.characterClass == '법사'}"><span
                                                                class="cls-Wizard">법사</span></c:when>
                                                        <c:otherwise><span
                                                                class="cls-Other">${member.characterClass}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </c:if>

                                            <c:set var="lastClass" value="${member.characterClass}" />

                                            <%-- Col 2: Name --%>
                                                <td class="sticky-col-2">
                                                    <c:set var="attendCount" value="0" />
                                                    <c:forEach var="key" items="${sortedKeys}">
                                                        <c:if
                                                            test="${not empty dataMap[member.id][key] and dataMap[member.id][key] > 0}">
                                                            <c:set var="attendCount" value="${attendCount + 1}" />
                                                        </c:if>
                                                    </c:forEach>
                                                    <span style="font-weight:bold; color:#000;">${member.name}</span>
                                                    <span
                                                        style="font-size:0.75em; color:#666;">(${attendCount}/${fn:length(sortedKeys)})</span>
                                                </td>

                                                <%-- Data Cells --%>
                                                    <c:forEach var="key" items="${sortedKeys}">
                                                        <td class="attend-cell" data-member-id="${member.id}"
                                                            data-schedule-id="${columnInfoMap[key][3]}">
                                                            <c:set var="val" value="${dataMap[member.id][key]}" />
                                                            <c:choose>
                                                                <c:when test="${not empty val and val > 0}"><span
                                                                        class="attended">O</span></c:when>
                                                                <c:otherwise><span class="no-attend">.</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                    </c:forEach>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>

                <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
                <script>
                    let isEditMode = false;

                    function toggleEditMode() {
                        isEditMode = !isEditMode;
                        const btn = document.getElementById('editToggleBtn');
                        const container = document.querySelector('.log-container');

                        if (isEditMode) {
                            btn.textContent = "수정모드 끄기";
                            btn.classList.add('active');
                            container.classList.add('edit-mode');
                            alert("수정 모드가 켜졌습니다.\n셀을 클릭하여 출석 상태를 변경하세요.");
                        } else {
                            btn.textContent = "수정모드 켜기";
                            btn.classList.remove('active');
                            container.classList.remove('edit-mode');
                        }
                    }

                    // Event Delegation for Table Clicks
                    $(document).on('click', '.attend-cell', function () {
                        if (!isEditMode) return;

                        const cell = $(this);
                        const memberId = cell.data('member-id');
                        const scheduleId = cell.data('schedule-id');

                        if (!memberId || !scheduleId) {
                            alert("데이터 정보가 부족하여 수정할 수 없습니다.");
                            return;
                        }

                        // Optimistic UI Update (or Wait for server) -> Let's wait for server for safety
                        $.post('${pageContext.request.contextPath}/admin/attendance/toggle', {
                            memberId: memberId,
                            scheduleId: scheduleId
                        }, function (response) {
                            if (response === 'added') {
                                cell.html('<span class="attended">O</span>');
                            } else if (response === 'deleted') {
                                cell.html('<span class="no-attend">.</span>');
                            } else {
                                alert("수정 실패: " + response);
                            }
                        }).fail(function () {
                            alert("서버 통신 오류");
                        });
                    });
                </script>
            </body>

            </html>