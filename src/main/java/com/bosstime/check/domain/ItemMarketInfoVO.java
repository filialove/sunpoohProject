package com.bosstime.check.domain;

import lombok.Data;

@Data
public class ItemMarketInfoVO {
    private String itemName;
    private long price;
    private String serverName;

    public ItemMarketInfoVO(String itemName, long price, String serverName) {
        this.itemName = itemName;
        this.price = price;
        this.serverName = serverName;
    }
}
