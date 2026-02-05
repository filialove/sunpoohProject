package com.bosstime.check.domain;

import java.util.ArrayList;
import java.util.List;

import lombok.Data;

@Data
public class MarketResultVO implements Comparable<MarketResultVO> {
    private String serverName; // e.g. "Deporoju 1"
    private List<String> availableItems = new ArrayList<>(); // Names of items found
    private long totalPrice; // Total price of found items
    private int matchCount; // How many of the requested items were found

    @Override
    public int compareTo(MarketResultVO o) {
        // Sort priority:
        // 1. Match Count Descending (More items found is better)
        // 2. Total Price Ascending (Cheaper is better)
        if (this.matchCount != o.matchCount) {
            return o.matchCount - this.matchCount;
        }
        return Long.compare(this.totalPrice, o.totalPrice);
    }
}
