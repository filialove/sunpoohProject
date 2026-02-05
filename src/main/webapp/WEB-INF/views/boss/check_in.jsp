<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <!DOCTYPE html>
        <html>

        <head>
            <meta charset="UTF-8">
            <title>Boss Attendance Check</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
            <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
            <!-- Include Global Alert script -->
            <script src="${pageContext.request.contextPath}/resources/js/alert.js"></script>
        </head>

        <body>

            <div class="container" style="max-width: 1400px;">
                <h1>⚔️ 보스 출석 체크 ⚔️</h1>
                <div style="text-align: center; margin-bottom: 20px;">
                    <a href="${pageContext.request.contextPath}/admin/check">대시보드로 돌아가기</a>
                </div>

                <form id="attendanceForm">
                    <div style="display: flex; gap: 30px; align-items: flex-start; justify-content: center;">

                        <!-- Left: Boss Card -->
                        <div
                            style="flex: 0 0 350px; background: #FFFFFF; padding: 40px; border-radius: 10px; text-align: center; border: 2px solid var(--accent-color); box-shadow: 0 0 15px rgba(211, 84, 0, 0.4);">
                            <h2
                                style="color: var(--accent-color); font-size: 2.2rem; margin-bottom: 15px; font-weight: 900;">
                                ${boss.spawnTime}</h2>
                            <h3 style="font-size: 1.2rem; color: #000000; font-weight: bold;">(${boss.name})</h3>
                            <p style="font-size: 1.1rem; color: #333333; font-weight: bold;">보스 젠 시간입니다!<br>출석 인원을
                                체크해주세요.</p>
                            <input type="hidden" id="selectedScheduleId" name="scheduleId" value="${boss.id}">
                        </div>

                        <!-- Right: Member Checklist -->
                        <div
                            style="flex: 1; background: #FFFFFF; padding: 30px; border-radius: 10px; border: 1px solid #F5CBA7;">
                            <h3 style="color: #000000; font-weight: bold;">참여 인원 선택</h3>
                            <div style="text-align: right; marginBottom: 10px;">
                                <button type="button" class="btn btn-secondary" onclick="toggleAllMembers()">전체
                                    선택/해제</button>
                            </div>
                            <!-- Horizontal Flex Container for Class Columns -->
                            <div class="member-grid-container"
                                style="display: flex; gap: 15px; overflow-x: auto; padding-bottom: 10px;">
                                <c:forEach var="entry" items="${groupedMembers}">
                                    <c:if test="${not empty entry.value}">
                                        <!-- Individual Class Column -->
                                        <div class="class-group"
                                            style="flex: 0 0 250px; display: flex; flex-direction: column; background: #FFFFFF; border: 1px solid #F5CBA7; border-radius: 5px; height: 60vh;">
                                            <h4
                                                style="margin: 0; padding: 10px; background: #FEF9E7; color: #000000; text-align: center; border-bottom: 1px solid #F5CBA7; position: sticky; top: 0; z-index: 1; font-weight: 800;">
                                                ${entry.key} <span
                                                    style="font-size: 0.8em; color: #555;">(${entry.value.size()})</span>
                                            </h4>

                                            <div class="member-list-scroll"
                                                style="flex: 1; overflow-y: auto; padding: 10px;">
                                                <div style="display: flex; flex-direction: column; gap: 8px;">
                                                    <c:forEach var="member" items="${entry.value}">
                                                        <div class="member-item" onclick="toggleCheckbox(this)"
                                                            style="padding: 8px; background: #FFF; border: 1px solid #FAD7A0; border-radius: 4px; cursor: pointer; display: flex; align-items: center; justify-content: space-between; color: #000;">
                                                            <span style="font-weight: bold;">${member.name}</span>
                                                            <input type="checkbox" name="memberIds" value="${member.id}"
                                                                id="m_${member.id}" style="transform: scale(1.2);">
                                                        </div>
                                                    </c:forEach>
                                                </div>
                                            </div>
                                        </div>
                                    </c:if>
                                </c:forEach>
                            </div>
                        </div>
                    </div>

                    <div style="text-align: center; margin-top: 30px;">
                        <button type="button" class="btn" onclick="submitAttendance()"
                            style="font-size: 1.2rem; padding: 15px 40px;">✅ 출석 체크 완료</button>
                    </div>
                </form>
            </div>

            <script>
                function toggleCheckbox(div) {
                    if (event.target.type !== 'checkbox') {
                        const checkbox = $(div).find('input[type="checkbox"]');
                        checkbox.prop('checked', !checkbox.prop('checked'));
                        $(div).toggleClass('selected');
                    } else {
                        $(div).toggleClass('selected'); // Sync visual state
                    }
                }

                function toggleAllMembers() {
                    const checkboxes = $('input[name="memberIds"]');
                    const allChecked = checkboxes.length === checkboxes.filter(':checked').length;
                    checkboxes.prop('checked', !allChecked);

                    // Update visual style
                    $('.member-item').each(function () {
                        if (!allChecked) $(this).addClass('selected');
                        else $(this).removeClass('selected');
                    });
                }

                function submitAttendance() {
                    const scheduleId = $('#selectedScheduleId').val();
                    const memberIds = [];

                    $('input[name="memberIds"]:checked').each(function () {
                        memberIds.push($(this).val());
                    });

                    if (memberIds.length === 0) {
                        alert("참여한 멤버를 선택해주세요!");
                        return;
                    }

                    $.ajax({
                        type: 'POST',
                        url: '${pageContext.request.contextPath}/admin/check-in',
                        traditional: true,
                        data: {
                            scheduleId: scheduleId,
                            memberIds: memberIds
                        },
                        success: function (response) {
                            alert('출석 체크 완료! (기록: ' + response + '명)');
                            window.location.href = '${pageContext.request.contextPath}/admin/check'; // Return to dashboard
                        },
                        error: function () {
                            alert('오류가 발생했습니다.');
                        }
                    });
                }
            </script>

            <style>
                /* Additional style for check_in page */
                .member-item.selected {
                    background-color: var(--success-color);
                    border: 1px solid var(--accent-color);
                }
            </style>

        </body>

        </html>