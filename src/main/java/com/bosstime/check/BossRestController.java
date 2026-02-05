package com.bosstime.check;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.bosstime.check.domain.BossScheduleVO;
import com.bosstime.check.service.BossService;

@RestController
public class BossRestController {

    @Autowired
    private BossService bossService;

    @GetMapping(value = "/api/boss/upcoming", produces = "application/json; charset=UTF-8")
    public BossScheduleVO getUpcomingBoss() {
        // Simple logic: Get all bosses and find the nearest one in the future (0~10
        // mins)
        // For efficiency, we might want to move this filtering to Service or SQL,
        // but for now, we'll reuse getScheduleList and filter in Java or add a service
        // method.
        // Actually, let's keep it simple: Return the FIRST boss that matches the 'alert
        // window' criteria.

        // This is a simplified example. Ideally, Service should have
        // `getNearestBoss()`.
        List<BossScheduleVO> list = bossService.getScheduleList();

        // Current Time
        java.time.LocalTime now = java.time.LocalTime.now();
        int currentMinutes = now.getHour() * 60 + now.getMinute();

        for (BossScheduleVO boss : list) {
            String[] parts = boss.getSpawnTime().split(":");
            int bossMinutes = Integer.parseInt(parts[0]) * 60 + Integer.parseInt(parts[1]);

            int diff = bossMinutes - currentMinutes;

            // Alert window: 0 to 10 minutes before spawn
            if (diff >= 0 && diff <= 10) {
                return boss;
            }
        }

        return null; // No boss upcoming in 10 mins
    }
}
