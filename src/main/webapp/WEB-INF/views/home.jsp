<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
	<%@ page session="false" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
		<!DOCTYPE html>
		<html>

		<head>
			<meta charset="UTF-8">
			<title>혈맹 관리 시스템</title>
			<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css?v=2">
		</head>

		<body>
			<div class="container" style="text-align: center; margin-top: 100px;">
				<h1 style="font-size: 3rem; margin-bottom: 20px;">⚔️ 혈맹 관리 시스템 ⚔️</h1>

				<p style="color: #aaa; margin-bottom: 50px;">
					현재 서버 시간: ${serverTime}
				</p>

				<div class="menu-grid"
					style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; max-width: 800px; margin: 0 auto;">

					<!-- Boss Attendance -->
					<div class="menu-card" onclick="location.href='admin/check'"
						style="background: var(--card-bg); padding: 30px; border-radius: 15px; cursor: pointer; transition: transform 0.2s; border: 1px solid #2a2a40;">
						<h2 style="color: var(--accent-color);">🛡️ 보스 출석 관리</h2>
						<p>보스 젠 시간 확인 및<br>참여 인원 출석 체크</p>
					</div>

					<!-- Member Management -->
					<div class="menu-card" onclick="location.href='members'"
						style="background: var(--card-bg); padding: 30px; border-radius: 15px; cursor: pointer; transition: transform 0.2s; border: 1px solid #2a2a40;">
						<h2 style="color: #4facfe;">👥 혈맹원 관리</h2>
						<p>혈맹원 목록 조회,<br>신규 가입 및 추방</p>
					</div>

					<!-- Market Search -->
					<div class="menu-card" onclick="location.href='market/search'"
						style="background: var(--card-bg); padding: 30px; border-radius: 15px; cursor: pointer; transition: transform 0.2s; border: 1px solid #2a2a40;">
						<h2 style="color: gold;">💎 최저가 서버 찾기</h2>
						<p>여러 물품을 한 번에 검색하여<br>최적의 서버 추천</p>
					</div>

					<!-- Member Join -->
					<div class="menu-card" onclick="location.href='member/join'"
						style="background: var(--card-bg); padding: 30px; border-radius: 15px; cursor: pointer; transition: transform 0.2s; border: 1px solid #2a2a40;">
						<h2 style="color: #ff6b6b;">📝 회원가입</h2>
						<p>혈맹원 등록 및<br>아이디/닉네임 생성</p>
					</div>

				</div>
			</div>

			<style>
				/* Special Background for Main Page Only */
				body {
					background-image: url('${pageContext.request.contextPath}/resources/images/bg_new.png');
					background-size: cover;
					background-attachment: fixed;
					background-position: center;
				}

				.menu-card:hover {
					transform: translateY(-5px);
					box-shadow: 0 10px 20px rgba(0, 0, 0, 0.3);
					background: #1f2a48 !important;
				}
			</style>
		</body>

		</html>