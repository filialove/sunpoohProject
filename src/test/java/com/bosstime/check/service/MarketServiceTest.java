package com.bosstime.check.service;

import java.util.ArrayList;
import java.util.List;

import org.junit.Test;
import org.junit.runner.RunWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;

import com.bosstime.check.domain.MarketResultVO;

@RunWith(SpringJUnit4ClassRunner.class)
@ContextConfiguration(locations = { "file:src/main/webapp/WEB-INF/spring/root-context.xml",
        "file:src/main/webapp/WEB-INF/spring/appServlet/servlet-context.xml" })
public class MarketServiceTest {

    @Autowired
    private MarketService marketService;

    @Test
    public void testAnalyzeMarket() {
        System.out.println("================ TEST START ================");
        List<String> inputs = new ArrayList<>();
        inputs.add("+0 마족의 검"); // Search for +0 to ensure results

        List<MarketResultVO> results = marketService.analyzeMarket(inputs, "all");

        System.out.println("Result Size: " + results.size());
        for (MarketResultVO res : results) {
            System.out.println("Server: " + res.getServerName() + " | Match: " + res.getMatchCount() + " | "
                    + res.getAvailableItems());
        }
        System.out.println("================ TEST END ================");
    }
}
