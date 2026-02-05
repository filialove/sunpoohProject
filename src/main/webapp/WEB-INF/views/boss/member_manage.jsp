<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
            <!DOCTYPE html>
            <html>

            <head>
                <meta charset="UTF-8">
                <title>Member Management</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
            </head>

            <body>
                <div class="container">
                    <h1>🛡️ 혈맹원 관리 🛡️</h1>
                    <div style="text-align: center; margin-bottom: 20px;">
                        <a href="${pageContext.request.contextPath}/">홈으로</a> |
                        <a href="${pageContext.request.contextPath}/admin/check">보스 출석 체크</a>
                    </div>

                    <!-- Add Member Form -->
                    <!-- Removed simplistic add form as we have join page, but keeping simple quick add if needed, or maybe removing it to encourage full signup? 
                     User asked for "Member management" to be Korean. The previous form only took name. 
                     Let's keep the list focus but maybe remove the quick 'add member' since we have a sign up page now? 
                     Or better, Redirect 'Add Member' to the join page or make it a button. 
                     The user said "회원가입만 해서 디비에 있으면 되거든", implying they might use the join page.
                     But let's keep the table focus.
                -->

                    <div style="display: flex; justify-content: space-between; margin-bottom: 10px;">
                        <div>
                            <button class="btn btn-secondary"
                                onclick="location.href='${pageContext.request.contextPath}/members'">가입순</button>
                            <button class="btn btn-secondary"
                                onclick="location.href='${pageContext.request.contextPath}/members?sort=age_asc'">나이순
                                (오름)</button>
                            <button class="btn btn-secondary"
                                onclick="location.href='${pageContext.request.contextPath}/members?sort=age_desc'">나이순
                                (내림)</button>
                            <button class="btn btn-secondary"
                                onclick="location.href='${pageContext.request.contextPath}/members?sort=class_asc'">클래스순</button>
                        </div>
                        <div style="text-align: right;">
                            <button class="btn"
                                onclick="location.href='${pageContext.request.contextPath}/member/join'">+ 신규 회원
                                등록</button>
                        </div>
                    </div>

                    <!-- Member List -->
                    <table>
                        <thead>
                            <tr>
                                <th>No</th>
                                <th>로그인 ID</th>
                                <th>닉네임(이름)</th>
                                <th>클래스</th>
                                <th>나이</th>
                                <th>전화번호</th>
                                <th>가입일</th>
                                <th>관리</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="member" items="${members}" varStatus="status">
                                <tr>
                                    <td>${status.count}</td>
                                    <td>${member.userId}</td>
                                    <td>${member.name}</td>
                                    <td>${member.characterClass}</td>
                                    <td>${member.age}</td>
                                    <td>${member.phone}</td>
                                    <td>
                                        <fmt:formatDate value="${member.joinDate}" pattern="yyyy년 M월 d일 HH:mm" />
                                    </td>
                                    <td>
                                        <button type="button" class="btn" style="padding: 5px 10px; font-size: 0.9rem;"
                                            onclick="openEditModal('${member.id}', '${member.userId}', '${member.name}', '${member.characterClass}', '${member.age}', '${member.phone}', '${member.password}')">수정</button>
                                        <form action="${pageContext.request.contextPath}/members/delete" method="post"
                                            style="display:inline;">
                                            <input type="hidden" name="id" value="${member.id}">
                                            <button type="submit" class="btn btn-danger"
                                                style="padding: 5px 10px; font-size: 0.9rem;"
                                                onclick="return confirm('정말 삭제하시겠습니까?')">삭제</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <!-- Edit Modal -->
                <div id="editModal" class="modal">
                    <div class="modal-content" style="max-width: 500px;">
                        <span class="close" onclick="closeEditModal()">&times;</span>
                        <h2>회원 정보 수정</h2>
                        <form action="${pageContext.request.contextPath}/members/update" method="post">
                            <input type="hidden" id="edit_id" name="id">

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">로그인 ID</label>
                                <input type="text" id="edit_userId" name="userId" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 10px;"
                                    required>
                            </div>

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">비밀번호</label>
                                <input type="text" id="edit_password" name="password" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 10px;"
                                    required>
                            </div>

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">닉네임 (인게임)</label>
                                <input type="text" id="edit_name" name="name" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 10px;">
                            </div>

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">클래스</label>
                                <input type="text" id="edit_characterClass" name="characterClass" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 10px;">
                            </div>

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">나이</label>
                                <input type="number" id="edit_age" name="age" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 10px;"
                                    required>
                            </div>

                            <div class="form-group" style="text-align: left;">
                                <label style="color: #aaa;">전화번호</label>
                                <input type="text" id="edit_phone" name="phone" class="form-input"
                                    style="width: 100%; padding: 10px; background: #1a1a2e; border: 1px solid #444; color: white; margin-bottom: 15px;"
                                    required>
                            </div>

                            <button type="submit" class="btn" style="width: 100%;">수정 완료</button>
                        </form>
                    </div>
                </div>

                <style>
                    /* Modal Styles */
                    .modal {
                        display: none;
                        position: fixed;
                        z-index: 100;
                        left: 0;
                        top: 0;
                        width: 100%;
                        height: 100%;
                        overflow: auto;
                        background-color: rgba(0, 0, 0, 0.7);
                    }

                    .modal-content {
                        background-color: var(--card-bg);
                        margin: 10% auto;
                        padding: 30px;
                        border: 1px solid #888;
                        border-radius: 15px;
                        box-shadow: 0 5px 20px rgba(0, 0, 0, 0.5);
                        text-align: center;
                    }

                    .close {
                        color: #aaa;
                        float: right;
                        font-size: 28px;
                        font-weight: bold;
                        cursor: pointer;
                    }

                    .close:hover,
                    .close:focus {
                        color: white;
                        text-decoration: none;
                        cursor: pointer;
                    }
                </style>

                <script>
                    function openEditModal(id, userId, name, characterClass, age, phone, password) {
                        document.getElementById('edit_id').value = id;
                        document.getElementById('edit_userId').value = userId;
                        document.getElementById('edit_name').value = name;
                        document.getElementById('edit_characterClass').value = characterClass;
                        document.getElementById('edit_age').value = age;
                        document.getElementById('edit_phone').value = phone;
                        document.getElementById('edit_password').value = password; // Warning: Simple implementation

                        document.getElementById('editModal').style.display = "block";
                    }

                    function closeEditModal() {
                        document.getElementById('editModal').style.display = "none";
                    }

                    // Close modal if clicked outside
                    window.onclick = function (event) {
                        if (event.target == document.getElementById('editModal')) {
                            closeEditModal();
                        }
                    }
                </script>
            </body>

            </html>