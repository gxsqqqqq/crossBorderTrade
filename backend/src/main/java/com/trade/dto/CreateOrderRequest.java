package com.trade.dto;

import lombok.Data;

@Data
public class CreateOrderRequest {
    private String buyerName;
    private String sellerName;
    private String goodsDesc;
    private Long amount;
    private String docHash;
    private String remark;
}
