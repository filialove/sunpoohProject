package com.bosstime.check.domain;

import java.util.Date;
import lombok.Data;

@Data
public class AttendanceVO {
    private Long id;
    private Long memberId;
    private Long scheduleId;
    private Date checkTime;
    private int pointType; // 1, 2, 3

    // For join results
    private String memberName;
    private String bossName;
    private String spawnTime;
}
