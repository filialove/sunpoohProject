package com.bosstime.check.service;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.web.client.RestTemplate;

import com.bosstime.check.domain.ItemMarketInfoVO;
import com.bosstime.check.domain.MarketResultVO;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

public class MarketServiceTester {

    private static final String API_URL = "https://api-goats.plaync.com/lms/v2.0/price/search/item";
    private static RestTemplate restTemplate = new RestTemplate();
    private static ObjectMapper mapper = new ObjectMapper();

    public static void main(String[] args) {
        System.out.println("Starting Market Service Test...");
        List<String> inputs = new ArrayList<>();
        inputs.add("+7 마족의 검");

        MarketServiceTester tester = new MarketServiceTester();
        List<MarketResultVO> results = tester.analyzeMarket(inputs);

        System.out.println("Results count: " + results.size());
        for (MarketResultVO res : results) {
            System.out.println("Server: " + res.getServerName() + ", Count: " + res.getMatchCount());
        }
    }

    public List<MarketResultVO> analyzeMarket(List<String> searchInputs) {
        List<ItemMarketInfoVO> rawMarketData = new ArrayList<>();

        for (String input : searchInputs) {
            if (input == null || input.trim().isEmpty())
                continue;

            ParsedItem parsed = parseSearchInput(input);
            System.out.println("Parsed: " + parsed.cleanName + ", Level: " + parsed.enchantLevel);

            rawMarketData.addAll(fetchItemData(parsed));
        }

        Map<String, MarketResultVO> serverMap = new HashMap<>();

        for (ItemMarketInfoVO info : rawMarketData) {
            String server = info.getServerName();
            if (!serverMap.containsKey(server)) {
                MarketResultVO vo = new MarketResultVO();
                vo.setServerName(server);
                serverMap.put(server, vo);
            }
            MarketResultVO serverVO = serverMap.get(server);

            if (!serverVO.getAvailableItems().contains(info.getItemName())) {
                serverVO.getAvailableItems().add(info.getItemName());
                serverVO.setMatchCount(serverVO.getMatchCount() + 1);
                serverVO.setTotalPrice(serverVO.getTotalPrice() + info.getPrice());
            }
        }

        List<MarketResultVO> results = new ArrayList<>(serverMap.values());
        Collections.sort(results);
        return results;
    }

    private ParsedItem parseSearchInput(String input) {
        Pattern p = Pattern.compile("\\+(\\d+)");
        Matcher m = p.matcher(input);

        int enchantLevel = 0;
        String cleanName = input;

        if (m.find()) {
            enchantLevel = Integer.parseInt(m.group(1));
            cleanName = input.replace(m.group(0), "").trim();
        }
        return new ParsedItem(input, cleanName, enchantLevel);
    }

    private List<ItemMarketInfoVO> fetchItemData(ParsedItem item) {
        List<ItemMarketInfoVO> list = new ArrayList<>();
        try {
            String encodedKeyword = URLEncoder.encode(item.cleanName, StandardCharsets.UTF_8.toString());
            String url = API_URL + "?searchKeyword=" + encodedKeyword + "&locale=ko-KR&size=100&sale=true&page=1";

            System.out.println("Fetching URL: " + url);

            HttpHeaders headers = new HttpHeaders();
            headers.set("User-Agent",
                    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36");
            headers.set("Referer", "https://lineagem.plaync.com/");
            headers.set("Origin", "https://lineagem.plaync.com");

            HttpEntity<String> entity = new HttpEntity<>(headers);

            ResponseEntity<String> response = restTemplate.exchange(url, HttpMethod.GET, entity, String.class);
            System.out.println("Response Status: " + response.getStatusCode());

            if (response.getStatusCode().is2xxSuccessful()) {
                JsonNode root = mapper.readTree(response.getBody());
                JsonNode contents = root.path("contents");

                System.out.println("Contents size: " + (contents.isArray() ? contents.size() : "Not Array"));

                if (contents.isArray()) {
                    for (JsonNode node : contents) {
                        int enchant = node.path("enchantLevel").asInt();
                        if (enchant == item.enchantLevel) {
                            String serverName = node.path("serverName").asText();
                            double price = node.path("nowMinUnitPrice").asDouble();
                            list.add(new ItemMarketInfoVO(item.originalInput, (long) price, serverName));
                        }
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("API Error: " + e.getMessage());
        }
        return list;
    }

    class ParsedItem {
        String originalInput;
        String cleanName;
        int enchantLevel;

        public ParsedItem(String original, String clean, int enchant) {
            this.originalInput = original;
            this.cleanName = clean;
            this.enchantLevel = enchant;
        }
    }
}
