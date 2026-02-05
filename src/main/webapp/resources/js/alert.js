
// Check every 30 seconds
setInterval(checkUpcomingBoss, 30000);

let lastAlertId = null;

function checkUpcomingBoss() {
    $.ajax({
        url: '/check/api/boss/upcoming', // Request URL (Context Path 'check' assumed)
        type: 'GET',
        dataType: 'json',
        success: function (boss) {
            if (boss && boss.id) {
                if (lastAlertId !== boss.id) {
                    lastAlertId = boss.id;

                    const confirmed = confirm("🔔 곧 [" + boss.spawnTime + "] 보스 타임입니다!\n(" + boss.name + ")\n\n출석 체크 페이지로 이동하시겠습니까?");

                    if (confirmed) {
                        // Redirect to check-in page
                        window.location.href = "/check/admin/check-in-form?id=" + boss.id;
                    }
                }
            }
        },
        error: function (e) {
            console.log("Boss Check Error", e);
        }
    });
}
