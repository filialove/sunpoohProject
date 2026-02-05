package com.bosstime.check.mapper;

import java.util.List;

import com.bosstime.check.domain.AttendanceVO;
import com.bosstime.check.domain.BossScheduleVO;
import com.bosstime.check.domain.MemberVO;

import org.apache.ibatis.annotations.Param;

public interface BossMapper {

    // Schedule
    List<BossScheduleVO> getScheduleList();

    BossScheduleVO getSchedule(Long id);

    void insertSchedule(BossScheduleVO schedule);

    // Members
    List<MemberVO> getMemberList(@Param("sort") String sort);

    void insertMember(MemberVO member);

    void updateMember(MemberVO member);

    void deleteMember(Long id);

    MemberVO getMember(Long id);

    // Attendance
    public void insertAttendance(AttendanceVO attendance);

    public List<AttendanceVO> getAttendanceList();

    public int checkAttendanceExists(@Param("memberId") Long memberId, @Param("scheduleId") Long scheduleId);

    public void deleteAttendance(@Param("memberId") Long memberId, @Param("scheduleId") Long scheduleId);
}
