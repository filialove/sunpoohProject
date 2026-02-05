package com.bosstime.check.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.bosstime.check.domain.MemberVO;
import com.bosstime.check.mapper.MemberMapper;

import lombok.Setter;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import lombok.Setter;

@Service
public class MemberServiceImpl implements MemberService {

    private static final Logger log = LoggerFactory.getLogger(MemberServiceImpl.class);

    @Setter(onMethod_ = @Autowired)
    private MemberMapper mapper;

    @Override
    public void register(MemberVO member) {
        log.info("register......" + member);
        mapper.insertMember(member);
    }

    @Override
    public boolean isIdDuplicated(String userId) {
        log.info("checkId......" + userId);
        return mapper.checkId(userId) > 0;
    }
}
