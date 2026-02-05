package com.bosstime.check.mapper;

import com.bosstime.check.domain.MemberVO;

public interface MemberMapper {

    public void insertMember(MemberVO member);

    public int checkId(String userId);

}
