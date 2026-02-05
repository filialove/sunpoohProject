package com.bosstime.check.domain;

import java.util.Date;
import lombok.Data;

@Data
public class MemberVO {
    private Long id;
    private String userId;
    private String password;
    private String name;
    private String characterClass;
    private int age;
    private String phone;
    private Date joinDate;
}
