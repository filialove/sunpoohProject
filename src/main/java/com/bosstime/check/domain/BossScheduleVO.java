package com.bosstime.check.domain;

import lombok.Data;

@Data
public class BossScheduleVO {
    private Long id;
    private String name;
    private String spawnTime; // HH:mm
    private String dayOfWeek; // Nullable
    private String groupId;
}
