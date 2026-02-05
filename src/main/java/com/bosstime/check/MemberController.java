package com.bosstime.check;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.bosstime.check.domain.MemberVO;
import com.bosstime.check.service.MemberService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import lombok.Setter;

@Controller
@RequestMapping("/member/*")
public class MemberController {

    private static final Logger log = LoggerFactory.getLogger(MemberController.class);

    @Setter(onMethod_ = @Autowired)
    private MemberService service;

    @GetMapping("/join")
    public void join() {
        log.info("join get......");
    }

    @PostMapping("/join")
    public String join(MemberVO member, RedirectAttributes rttr) {
        log.info("join post......" + member);

        service.register(member);

        rttr.addFlashAttribute("result", member.getUserId());
        return "redirect:/"; // Redirect to home after success
    }
}
