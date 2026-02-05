package com.bosstime.check.service;

import java.net.URI;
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
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import com.bosstime.check.domain.ItemMarketInfoVO;
import com.bosstime.check.domain.MarketResultVO;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service
public class MarketService {

    private static final String API_URL = "https://api-goats.plaync.com/lms/v2.0/price/search/item";
    private RestTemplate restTemplate = new RestTemplate();
    private ObjectMapper mapper = new ObjectMapper();

    public List<MarketResultVO> analyzeMarket(List<String> searchInputs, String serverGroup) {
        // 1. 모든 아이템 데이터 조회
        List<ItemMarketInfoVO> rawMarketData = new ArrayList<>();

        for (String input : searchInputs) {
            if (input == null || input.trim().isEmpty())
                continue;

            // 인챈트 레벨 파싱 (예: "+7 마족의 검" -> 레벨:7, 이름:"마족의 검")
            ParsedItem parsed = parseSearchInput(input);

            rawMarketData.addAll(fetchItemData(parsed));
        }

        // 2. 서버별로 그룹화
        Map<String, MarketResultVO> serverMap = new HashMap<>();

        // 데이터 집계
        for (ItemMarketInfoVO info : rawMarketData) {
            String server = info.getServerName();

            // --- 서버 필터링 로직 ---
            boolean isReaperBalrog = server.startsWith("그림리퍼") || server.startsWith("발록");
            boolean isIslandWindawood = server.startsWith("말하는섬") || server.startsWith("윈다우드");
            boolean isGludioGrestia = server.startsWith("글루디오") || server.startsWith("그레시아");

            boolean match = false;

            switch (serverGroup) {
                case "reaper": // 1. 그림리퍼 & 발록
                    if (isReaperBalrog)
                        match = true;
                    break;
                case "island": // 2. 말하는섬 & 윈다우드
                    if (isIslandWindawood)
                        match = true;
                    break;
                case "gludio": // 3. 글루디오 & 그레시아
                    if (isGludioGrestia)
                        match = true;
                    break;
                case "others": // 4. 그 외 서버들
                    if (!isReaperBalrog && !isIslandWindawood && !isGludioGrestia)
                        match = true;
                    break;
                case "all":
                default:
                    match = true;
                    break;
            }

            if (!match)
                continue; // 필터에 맞지 않으면 건너뜀
            // -----------------------------

            if (!serverMap.containsKey(server)) {
                MarketResultVO vo = new MarketResultVO();
                vo.setServerName(server);
                serverMap.put(server, vo);
            }

            MarketResultVO serverVO = serverMap.get(server);

            // 로직: 중복 방지.
            // fetchItemData에서 특정 인챈트 레벨과 이름으로 이미 필터링했으므로,
            // 여기에 있는 결과는 사용자가 요청한 아이템과 일치하는 것들입니다.
            // 문제: 만약 사용자가 "+7 장궁"을 요청했고 서버 A에 3개가 있다면,
            // 매치 카운트를 1로 해야 할까요, 3으로 해야 할까요?
            // 보통 "서버 A에 [장궁]이 있다"는 것을 알고 싶어 하므로, 구별되는 검색 아이템당 1개로 칩니다.
            // VO에 있는 'itemName'은 "사용자 검색어" (예: "+7 장궁")로 설정되어 있습니다.

            // 가격 정보를 포함하여 표시 이름 생성
            String displayItemName = info.getItemName() + " (" + info.getPrice() + ")";

            // 이미 정확히 같은 아이템-가격 조합이 있는지 확인 (혹시 모를 중복 방지)
            // 'availableItems' 리스트에 포함되어 있는지 체크하여 중복을 피합니다.

            if (!serverVO.getAvailableItems().contains(displayItemName)) {
                serverVO.getAvailableItems().add(displayItemName);
                serverVO.setMatchCount(serverVO.getMatchCount() + 1);
                serverVO.setTotalPrice(serverVO.getTotalPrice() + info.getPrice());
            }
        }

        // 3. 리스트로 변환 및 정렬
        List<MarketResultVO> results = new ArrayList<>(serverMap.values());
        Collections.sort(results);

        return results;
    }

    private ParsedItem parseSearchInput(String input) {
        // 시작 부분에 있는 "+숫자" 또는 "숫자"를 찾기 위한 정규식
        // 지원 형식: "+7 아이템", "7 아이템", "+7아이템", "7아이템"
        // ^는 문자열 시작, \+?는 +기호가 있을수도 없을수도 있음, (\d+)는 숫자를 캡처, \s*는 공백 허용
        Pattern p = Pattern.compile("^\\+?(\\d+)\\s*");
        Matcher m = p.matcher(input);

        int enchantLevel = 0; // 기본값 0

        // 9장궁의 경우 9와 장궁으로 분리
        // 예: 입력값 "9장궁" -> m.group(1)="9", replaceFirst 후 "장궁"
        String cleanName = input;

        if (m.find()) {
            enchantLevel = Integer.parseInt(m.group(1));
            // 매칭된 부분의 끝 인덱스를 사용하여 이름 부분 추출
            cleanName = input.substring(m.end()).trim();
        }

        System.out.println(
                "[MarketService-Fix] 파싱 결과: 입력='" + input + "' -> 이름='" + cleanName + "', 인챈트=" + enchantLevel);

        return new ParsedItem(input, cleanName, enchantLevel);
    }

    private List<ItemMarketInfoVO> fetchItemData(ParsedItem item) {
        List<ItemMarketInfoVO> list = new ArrayList<>();
        int page = 1;
        int lastPage = 1;

        try {
            String encodedKeyword = URLEncoder.encode(item.cleanName, StandardCharsets.UTF_8.toString());

            // 페이지 순회
            while (page <= lastPage) {
                // 안전장치 (최대 50페이지 = 2500개 아이템)
                if (page > 50)
                    break;

                String urlStr = API_URL + "?searchKeyword=" + encodedKeyword + "&locale=ko-KR&size=50&sale=true&page="
                        + page;

                // RestTemplate이 % 문자를 이중 인코딩하는 것을 방지하기 위해 URI 객체 사용
                URI uri = URI.create(urlStr);

                // 디버깅: 요청 URL 확인
                System.out.println("[MarketService] 요청 URL (Page " + page + "): " + uri);

                HttpHeaders headers = new HttpHeaders();
                headers.set("User-Agent",
                        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36");
                headers.set("Referer", "https://lineagem.plaync.com/");
                headers.set("Origin", "https://lineagem.plaync.com");
                headers.set("Accept", "application/json, text/plain, */*");

                HttpEntity<String> entity = new HttpEntity<>(headers);

                ResponseEntity<byte[]> response = restTemplate.exchange(uri, HttpMethod.GET, entity, byte[].class);

                if (!response.getStatusCode().is2xxSuccessful()) {
                    break;
                }

                String responseBody = new String(response.getBody(), StandardCharsets.UTF_8);
                JsonNode root = mapper.readTree(responseBody);
                JsonNode contents = root.path("contents");

                // 첫 요청 시 마지막 페이지 번호 업데이트
                if (page == 1) {
                    lastPage = root.path("pagination").path("lastPage").asInt(1);
                    // System.out.println("[MarketService] Pagination: Total Pages " + lastPage + "
                    // for item " + item.cleanName);
                }

                if (contents.isArray()) {
                    for (JsonNode node : contents) {
                        int enchant = node.path("enchantLevel").asInt();
                        String apiItemName = node.path("itemName").asText();

                        // 정규화: 띄어쓰기를 제거하여 유연한 비교 수행
                        String nospacesApiName = apiItemName.replace(" ", "");
                        String nospacesSearchName = item.cleanName.replace(" ", "");

                        // 디버깅: 비교 로그 (너무 많이 뜨면 나중에 주석 처리)
                        // System.out.println("비교: API[" + nospacesApiName + "] vs 검색[" +
                        // nospacesSearchName + "] (Enchant: " + enchant + " vs " + item.enchantLevel +
                        // ")");

                        // 엄격한 이름 일치 (띄어쓰기 무시) + 인챈트 레벨 일치 확인
                        if (nospacesApiName.equals(nospacesSearchName) && enchant == item.enchantLevel) {
                            double price = node.path("nowMinUnitPrice").asDouble();
                            System.out.println("!! 매칭 성공 !! -> " + apiItemName + " (" + price + ")");
                            String serverName = node.path("serverName").asText();

                            list.add(new ItemMarketInfoVO(item.originalInput, (long) price, serverName));
                        }
                    }
                }

                // 다음 페이지
                page++;

                // API 요청 제한을 피하기 위한 약간의 대기 시간
                Thread.sleep(50);
            }

        } catch (Exception e) {
            System.err.println("[MarketService] API Error for: " + item.cleanName);
            e.printStackTrace();
        }
        return list;
    }

    // 헬퍼 클래스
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
