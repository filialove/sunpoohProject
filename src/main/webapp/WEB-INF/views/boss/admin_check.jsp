<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <!DOCTYPE html>
        <html>

        <head>
            <meta charset="UTF-8">
            <title>Boss Timetable Dashboard</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
            <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
        </head>

        <body>

            <div class="container">
                <h1>⚔️ 혈맹 보스 타임테이블 ⚔️</h1>
                <div style="text-align: center; margin-bottom: 20px;">
                    <a href="${pageContext.request.contextPath}/">홈으로</a> |
                    <a href="${pageContext.request.contextPath}/members">회원 관리</a> |
                    <a href="${pageContext.request.contextPath}/member/join">회원가입</a> |
                    <a href="${pageContext.request.contextPath}/admin/logs">출석부</a>
                </div>

                <%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

                    <!-- Dashboard: Just Show Bosses -->
                    <h2>보스 목록 (클릭하여 출석 체크)</h2>
                    <div class="boss-section">
                        <c:set var="lastGroup" value="" />
                        <c:set var="seenNames" value="" />

                        <c:forEach var="boss" items="${scheduleList}" varStatus="status">
                            <c:if test="${status.first}">
                                <div class="time-group">
                                    <div class="time-header-btn"
                                        onclick="location.href='${pageContext.request.contextPath}/admin/check-in-form?id=${boss.id}'">
                                        <h3>🕐 ${boss.groupId} <span style="font-size: 0.6em; color: #777;">(클릭하여
                                                출석체크)</span>
                                        </h3>
                                    </div>
                                    <div style="font-size: 0.9em; color: #555; margin-bottom: 10px;">
                                        <!-- List bosses simply -->
                                        <c:if test="${!fn:contains(seenNames, boss.name)}">
                                            ${boss.name}
                                            <c:set var="seenNames" value="${seenNames},${boss.name}" />
                                        </c:if>
                                        <c:set var="lastGroup" value="${boss.groupId}" />
                            </c:if>

                            <c:if test="${!status.first && boss.groupId != lastGroup}">
                    </div> <!-- Close boss list of prev group -->
            </div> <!-- Close previous group -->
            <c:set var="seenNames" value="" /> <%-- Reset seen names for new group --%>

                <div class="time-group">
                    <div class="time-header-btn"
                        onclick="location.href='${pageContext.request.contextPath}/admin/check-in-form?id=${boss.id}'">
                        <h3>🕐 ${boss.groupId} <span style="font-size: 0.6em; color: #777;">(클릭하여 출석체크)</span></h3>
                    </div>
                    <div style="font-size: 0.9em; color: #555; margin-bottom: 10px;">
                        <c:if test="${!fn:contains(seenNames, boss.name)}">
                            ${boss.name}
                            <c:set var="seenNames" value="${seenNames},${boss.name}" />
                        </c:if>
                        <c:set var="lastGroup" value="${boss.groupId}" />
                        </c:if>

                        <c:if test="${!status.first && boss.groupId == lastGroup}">
                            <c:if test="${!fn:contains(seenNames, boss.name)}">
                                , ${boss.name}
                                <c:set var="seenNames" value="${seenNames},${boss.name}" />
                            </c:if>
                        </c:if>

                        <%-- Close Last Group --%>
                            <c:if test="${status.last}">
                    </div>
                </div>
                </c:if>
                </c:forEach>
                </div>
                </div>

                <!-- Global Alert Script -->
                <script src="${pageContext.request.contextPath}/resources/js/alert.js"></script>

        </body>

        </html>