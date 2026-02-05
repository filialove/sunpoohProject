package com.bosstime.check.service;

import com.bosstime.check.domain.MemberVO;

public interface MemberService {

    public void register(MemberVO member);

    public boolean isIdDuplicated(String userId);

}
