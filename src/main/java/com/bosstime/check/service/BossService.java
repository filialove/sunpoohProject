package com.bosstime.check.service;

import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.bosstime.check.domain.AttendanceVO;
import com.bosstime.check.domain.BossScheduleVO;
import com.bosstime.check.domain.MemberVO;
import com.bosstime.check.mapper.BossMapper;

@Service
public class BossService {

    @Autowired
    private BossMapper bossMapper;

    public List<BossScheduleVO> getScheduleList() {
        return bossMapper.getScheduleList();
    }

    public BossScheduleVO getSchedule(Long id) {
        return bossMapper.getSchedule(id);
    }

    public void addSchedule(BossScheduleVO schedule) {
        bossMapper.insertSchedule(schedule);
    }

    public List<MemberVO> getMemberList() {
        return bossMapper.getMemberList(null);
    }

    public List<MemberVO> getMemberList(String sort) {
        return bossMapper.getMemberList(sort);
    }

    public void addMember(MemberVO member) {
        bossMapper.insertMember(member);
    }

    public void updateMember(MemberVO member) {
        bossMapper.updateMember(member);
    }

    public void deleteMember(Long id) {
        bossMapper.deleteMember(id);
    }

    public MemberVO getMember(Long id) {
        return bossMapper.getMember(id);
    }

    public List<AttendanceVO> getAttendanceList() {
        return bossMapper.getAttendanceList();
    }

    /**
     * Checks attendance for multiple members for a specific boss schedule.
     * Calculates points based on current time vs spawn time.
     */
    @Transactional
    public void checkAttendance(Long scheduleId, List<Long> memberIds) {
        BossScheduleVO schedule = bossMapper.getSchedule(scheduleId);
        Date now = new Date();

        int pointType = calculatePointType(now, schedule.getSpawnTime());

        // Save for each member
        for (Long memberId : memberIds) {
            AttendanceVO att = new AttendanceVO();
            att.setMemberId(memberId);
            att.setScheduleId(scheduleId);
            att.setCheckTime(now);
            att.setPointType(pointType); // 0 if failed

            bossMapper.insertAttendance(att);
        }
    }

    @Transactional
    public String toggleAttendance(Long memberId, Long scheduleId) {
        int count = bossMapper.checkAttendanceExists(memberId, scheduleId);

        if (count > 0) {
            bossMapper.deleteAttendance(memberId, scheduleId);
            return "deleted";
        } else {
            // Manual Add: Calculate points based on CURRENT time
            BossScheduleVO schedule = bossMapper.getSchedule(scheduleId);
            Date now = new Date();
            int pointType = calculatePointType(now, schedule.getSpawnTime());

            AttendanceVO att = new AttendanceVO();
            att.setMemberId(memberId);
            att.setScheduleId(scheduleId);
            att.setCheckTime(now);
            att.setPointType(pointType);

            bossMapper.insertAttendance(att);
            return "added";
        }
    }

    private int calculatePointType(Date checkTime, String spawnTimeStr) {
        try {
            // Parse spawn time (HH:mm) on current date
            Calendar spawnCal = Calendar.getInstance();
            spawnCal.setTime(checkTime);

            String[] parts = spawnTimeStr.split(":");
            int hour = Integer.parseInt(parts[0]);
            int minute = Integer.parseInt(parts[1]);

            spawnCal.set(Calendar.HOUR_OF_DAY, hour);
            spawnCal.set(Calendar.MINUTE, minute);
            spawnCal.set(Calendar.SECOND, 0);
            spawnCal.set(Calendar.MILLISECOND, 0);

            long diffMillis = checkTime.getTime() - spawnCal.getTimeInMillis();
            long diffMinutes = diffMillis / (60 * 1000);

            // Logic:
            // 1: -10 <= diff < -5
            // 2: -5 <= diff <= 0 (Before start) represented as negative minutes
            // 3. 0 < diff <= 5 (After start)

            if (diffMinutes >= -10 && diffMinutes < -5) {
                return 1;
            } else if (diffMinutes >= -5 && diffMinutes <= 0) {
                return 2;
            } else if (diffMinutes > 0 && diffMinutes <= 5) {
                return 3;
            } else {
                return 4; // Fail or invalid time -> Logged as 4
            }

        } catch (Exception e) {
            e.printStackTrace();
            return 4;
        }
    }
}
