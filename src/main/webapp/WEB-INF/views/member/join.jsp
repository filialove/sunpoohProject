<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <!DOCTYPE html>
        <html>

        <head>
            <meta charset="UTF-8">
            <title>회원가입</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css?v=3"> <%-- Bump
                Version --%>
                <style>
                    /* Force No Background Image for this page */
                    body {
                        background-image: none !important;
                        background-color: var(--bg-color) !important;
                    }

                    .join-container {
                        max-width: 500px;
                        margin: 50px auto;
                        padding: 40px;
                        background: #FFFFFF;
                        /* Explicit White */
                        border-radius: 15px;
                        box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
                        border: 2px solid #D35400;
                        /* Explicit Orange */
                    }

                    .join-title {
                        text-align: center;
                        margin-bottom: 30px;
                        color: #000000;
                        font-size: 2rem;
                        font-weight: 800;
                        text-shadow: 1px 1px 2px rgba(0, 0, 0, 0.1);
                    }

                    .form-group {
                        margin-bottom: 20px;
                    }

                    .form-label {
                        display: block;
                        margin-bottom: 8px;
                        color: #333333;
                        font-weight: bold;
                    }

                    .form-input {
                        width: 100%;
                        padding: 12px;
                        border-radius: 8px;
                        border: 1px solid #ddd;
                        background: #fff;
                        color: #000;
                        font-size: 1rem;
                        box-sizing: border-box;
                        transition: border-color 0.3s;
                    }

                    .form-input:focus {
                        border-color: #D35400;
                        outline: none;
                        box-shadow: 0 0 5px rgba(211, 84, 0, 0.3);
                    }

                    .btn-join {
                        width: 100%;
                        padding: 15px;
                        background: #D35400;
                        color: white;
                        border: none;
                        border-radius: 8px;
                        font-size: 1.1rem;
                        font-weight: bold;
                        cursor: pointer;
                        margin-top: 10px;
                        transition: 0.3s;
                    }

                    .btn-join:hover {
                        background: #A04000;
                        transform: translateY(-2px);
                    }

                    .back-link {
                        display: block;
                        text-align: center;
                        margin-top: 20px;
                        color: #333;
                        text-decoration: none;
                        font-weight: bold;
                    }

                    .back-link:hover {
                        color: #D35400;
                        text-decoration: underline;
                    }
                </style>
        </head>

        <body>

            <div class="join-container">
                <h1 class="join-title">회원가입</h1>

                <form action="${pageContext.request.contextPath}/member/join" method="post">
                    <div class="form-group">
                        <label class="form-label" for="userId">로그인 아이디</label>
                        <input type="text" id="userId" name="userId" class="form-input" required
                            placeholder="사용할 아이디를 입력하세요">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="password">비밀번호</label>
                        <input type="password" id="password" name="password" class="form-input" required
                            placeholder="비밀번호를 입력하세요">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="name">닉네임 (인게임 아이디)</label>
                        <input type="text" id="name" name="name" class="form-input" placeholder="게임 내 캐릭터 이름을 입력하세요">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="characterClass">클래스 (직업)</label>
                        <input type="text" id="characterClass" name="characterClass" class="form-input"
                            placeholder="예: 요정, 기사, 마법사">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="age">나이</label>
                        <input type="number" id="age" name="age" class="form-input" placeholder="나이를 입력하세요">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="phone">전화번호</label>
                        <input type="text" id="phone" name="phone" class="form-input" placeholder="전화번호를 입력하세요">
                    </div>

                    <button type="submit" class="btn-join">가입하기</button>
                </form>

                <a href="${pageContext.request.contextPath}/" class="back-link">홈으로 돌아가기</a>

                <div style="text-align:center; margin-top:20px; font-size:0.8rem; color:#999;">
                    Theme Updated:
                    <script>document.write(new Date().toLocaleTimeString());</script>
                </div>
            </div>

        </body>

        </html>