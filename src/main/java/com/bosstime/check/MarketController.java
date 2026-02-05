package com.bosstime.check;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.bosstime.check.domain.MarketResultVO;
import com.bosstime.check.service.MarketService;

@Controller
public class MarketController {

    @Autowired
    private MarketService marketService;

    @GetMapping("/market/search")
    public String searchPage() {
        return "market/search";
    }

    @PostMapping("/market/analyze")
    public String analyze(@RequestParam("items") List<String> items,
            @RequestParam(value = "serverGroup", defaultValue = "all") String serverGroup,
            Model model) {

        List<MarketResultVO> results = marketService.analyzeMarket(items, serverGroup);

        model.addAttribute("serverGroup", serverGroup);
        model.addAttribute("results", results);
        model.addAttribute("seachedItems", items);

        return "market/search";
    }
}
