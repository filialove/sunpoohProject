package com.bosstime.check;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import com.bosstime.check.domain.MemberVO;
import com.bosstime.check.service.BossService;

@Controller
public class BossController {

    @Autowired
    private BossService bossService;

    // In-memory Logger for debugging
    public static java.util.List<String> debugLogs = new java.util.ArrayList<>();

    // Member Management
    @GetMapping("/members")
    public String memberList(@RequestParam(value = "sort", required = false) String sort, Model model) {
        model.addAttribute("members", bossService.getMemberList(sort));
        return "boss/member_manage";
    }

    @PostMapping("/members/add")
    public String addMember(MemberVO member) {
        bossService.addMember(member);
        return "redirect:/members";
    }

    @PostMapping("/members/update")
    public String updateMember(MemberVO member) {
        bossService.updateMember(member);
        return "redirect:/members";
    }

    @PostMapping("/members/delete")
    public String deleteMember(@RequestParam("id") Long id) {
        bossService.deleteMember(id);
        return "redirect:/members";
    }

    // Admin Check-in
    @GetMapping("/admin/check")
    public String adminCheckPage(Model model) {
        model.addAttribute("scheduleList", bossService.getScheduleList());
        return "boss/admin_check";
    }

    @GetMapping("/admin/check-in-form")
    public String checkInForm(@RequestParam("id") Long scheduleId, Model model) {
        model.addAttribute("boss", bossService.getSchedule(scheduleId));

        List<MemberVO> allMembers = bossService.getMemberList();

        // Grouping
        java.util.Map<String, List<MemberVO>> groupedMembers = new java.util.LinkedHashMap<>();
        groupedMembers.put("군주", new java.util.ArrayList<>());
        groupedMembers.put("기사", new java.util.ArrayList<>());
        groupedMembers.put("요정", new java.util.ArrayList<>());
        groupedMembers.put("법사", new java.util.ArrayList<>());
        groupedMembers.put("기타", new java.util.ArrayList<>());

        for (MemberVO m : allMembers) {
            String c = m.getCharacterClass();
            if (c == null)
                c = "기타";

            if (groupedMembers.containsKey(c)) {
                groupedMembers.get(c).add(m);
            } else {
                groupedMembers.get("기타").add(m);
            }
        }

        // Remove empty groups if desired, or keep them.
        // User asked for specific order.

        model.addAttribute("groupedMembers", groupedMembers);
        return "boss/check_in";
    }

    @PostMapping("/admin/check-in")
    @ResponseBody
    public String checkIn(@RequestParam("scheduleId") Long scheduleId,
            @RequestParam(value = "memberIds", required = false) List<Long> memberIds) {

        debugLogs.add("checkIn invoked at " + new java.util.Date());
        debugLogs.add("Params - scheduleId: " + scheduleId);
        debugLogs.add("Params - memberIds: " + (memberIds == null ? "NULL" : memberIds.toString()));

        if (memberIds == null || memberIds.isEmpty()) {
            debugLogs.add("Error: memberIds is empty/null");
            return "0";
        }

        try {
            bossService.checkAttendance(scheduleId, memberIds);
            debugLogs.add("Success: Processed " + memberIds.size() + " members");
        } catch (Exception e) {
            debugLogs.add("Exception in Service: " + e.getMessage());
            e.printStackTrace();
            return "Error: " + e.getMessage();
        }

        return "Success";
    }

    @PostMapping("/admin/attendance/toggle")
    @ResponseBody
    public String toggleAttendance(@RequestParam("memberId") Long memberId,
            @RequestParam("scheduleId") Long scheduleId) {
        try {
            return bossService.toggleAttendance(memberId, scheduleId);
        } catch (Exception e) {
            e.printStackTrace();
            return "error";
        }
    }

    // View Logs (Matrix)
    @GetMapping("/admin/logs")
    public String viewLogs(Model model) {
        // 1. Get All Members (Sorted by Class logic if possible, or done in Java)
        // Service returns list sorted by sort param if provided, but default is ID.
        // Let's get class_asc or handle sorting manually.
        List<MemberVO> members = bossService.getMemberList("class_asc"); // Basic sort

        // Custom Sort for specific class order: Prince > Knight > Elf > Wizard > Other
        final List<String> classOrder = java.util.Arrays.asList("군주", "기사", "요정", "법사");
        members.sort((m1, m2) -> {
            String c1 = m1.getCharacterClass() == null ? "기타" : m1.getCharacterClass();
            String c2 = m2.getCharacterClass() == null ? "기타" : m2.getCharacterClass();
            int i1 = classOrder.indexOf(c1);
            int i2 = classOrder.indexOf(c2);
            if (i1 == -1)
                i1 = 99;
            if (i2 == -1)
                i2 = 99;
            if (i1 != i2)
                return i1 - i2;
            return m1.getName().compareTo(m2.getName());
        });

        // 2. Get All Logs
        List<com.bosstime.check.domain.AttendanceVO> logs = bossService.getAttendanceList();

        // 3. Process into Matrix
        // Cells: Map<MemberID, Map<ColumnKey, PointType>>
        // Columns: List<ColumnInfo>

        java.text.SimpleDateFormat keyFmt = new java.text.SimpleDateFormat("yyyyMMdd_HHmm");
        java.text.SimpleDateFormat showDayFmt = new java.text.SimpleDateFormat("MM/dd(E)");

        java.util.Map<String, String[]> columnInfoMap = new java.util.HashMap<>();
        // Key -> [ShowDay, ShowTime, BossName, ScheduleID]

        java.util.Set<String> columnKeySet = new java.util.HashSet<>();

        // Data Map: MemberID -> (ColumnKey -> PointType)
        java.util.Map<Long, java.util.Map<String, Integer>> dataMap = new java.util.HashMap<>();

        for (com.bosstime.check.domain.AttendanceVO log : logs) {
            // Generate Key: Date + SpawnTime (Group by Time ONLY)
            // Simplified Logic: Merge all bosses at 22:00 into one column "22:00"
            String dateStr = keyFmt.format(log.getCheckTime()).substring(0, 8); // yyyyMMdd
            String timeStr = (log.getSpawnTime() != null) ? log.getSpawnTime().trim() : "";
            String key = dateStr + "_" + timeStr;

            if (!columnKeySet.contains(key)) {
                columnKeySet.add(key);
                String[] info = new String[4];
                info[0] = showDayFmt.format(log.getCheckTime()); // 01/05(Mon)
                info[1] = timeStr; // 22:00 (Scheduled Time)
                info[2] = ""; // Boss Name ignored for simpler table
                info[3] = String.valueOf(log.getScheduleId()); // Store Schedule ID
                columnInfoMap.put(key, info);
            }

            // If multiple check-ins for same time, overwrite.
            dataMap.computeIfAbsent(log.getMemberId(), k -> new java.util.HashMap<>())
                    .put(key, log.getPointType());
        }

        // Sort Columns
        List<String> sortedKeys = new java.util.ArrayList<>(columnKeySet);
        java.util.Collections.sort(sortedKeys);

        // Calculate Class Counts for RowSpan AND Identify Class Endings
        java.util.Map<String, Integer> classCounts = new java.util.HashMap<>();
        java.util.Map<Integer, Boolean> classEndMap = new java.util.HashMap<>();

        for (int i = 0; i < members.size(); i++) {
            MemberVO m = members.get(i);
            String c = m.getCharacterClass() == null ? "기타" : m.getCharacterClass();
            classCounts.put(c, classCounts.getOrDefault(c, 0) + 1);

            // Check if this is the last member of this class
            boolean isLast = false;
            if (i == members.size() - 1) {
                isLast = true;
            } else {
                MemberVO next = members.get(i + 1);
                String nextC = next.getCharacterClass() == null ? "기타" : next.getCharacterClass();
                if (!c.equals(nextC)) {
                    isLast = true;
                }
            }
            classEndMap.put(i, isLast);
        }

        model.addAttribute("members", members);
        model.addAttribute("sortedKeys", sortedKeys);
        model.addAttribute("columnInfoMap", columnInfoMap);
        model.addAttribute("dataMap", dataMap);
        model.addAttribute("classCounts", classCounts);
        model.addAttribute("classEndMap", classEndMap);

        return "boss/logs";
    }

    // One-time Setup: Add Siege
    @GetMapping("/admin/add-siege")
    @ResponseBody
    public String addSiege() {
        com.bosstime.check.domain.BossScheduleVO siege = new com.bosstime.check.domain.BossScheduleVO();
        siege.setName("공성전");
        siege.setSpawnTime("22:30");
        siege.setGroupId("22시30분");
        bossService.addSchedule(siege);
        return "Siege Added! Go back to <a href='/check/admin/check'>Dashboard</a>";
    }

    // DEBUG ENDPOINT
    @GetMapping("/admin/debug")
    @ResponseBody
    public String debugDB() {
        StringBuilder sb = new StringBuilder();
        sb.append("<h1>System Debug</h1>");

        // Debug Logs
        sb.append("<h3>Recent Controller Logs</h3><ul>");
        if (debugLogs.isEmpty())
            sb.append("<li>No logs yet.</li>");
        for (String log : debugLogs) {
            sb.append("<li>").append(log).append("</li>");
        }
        sb.append("</ul>");

        // Members
        List<MemberVO> m = bossService.getMemberList();
        sb.append("<h3>Members Count: " + (m != null ? m.size() : "null") + "</h3>");

        // Schedules
        List<com.bosstime.check.domain.BossScheduleVO> s = bossService.getScheduleList();
        sb.append("<h3>Schedules Count: " + (s != null ? s.size() : "null") + "</h3>");

        // Logs
        List<com.bosstime.check.domain.AttendanceVO> logs = bossService.getAttendanceList();
        sb.append("<h3>Logs Count: " + (logs != null ? logs.size() : "null") + "</h3>");

        if (logs != null && !logs.isEmpty()) {
            sb.append(
                    "<table border='1'><tr><th>ID</th><th>MemberID</th><th>SchedID</th><th>Time</th><th>Point</th><th>Boss</th><th>SpawnTime</th></tr>");
            for (com.bosstime.check.domain.AttendanceVO l : logs) {
                sb.append("<tr>");
                sb.append("<td>").append(l.getId()).append("</td>");
                sb.append("<td>").append(l.getMemberId()).append("</td>");
                sb.append("<td>").append(l.getScheduleId()).append("</td>");
                sb.append("<td>").append(l.getCheckTime()).append("</td>");
                sb.append("<td>").append(l.getPointType()).append("</td>");
                sb.append("<td>").append(l.getBossName()).append("</td>");
                sb.append("<td>").append(l.getSpawnTime()).append("</td>");
                sb.append("</tr>");
            }
            sb.append("</table>");
        } else {
            sb.append("<p>No logs found.</p>");
        }

        return sb.toString();
    }
}
