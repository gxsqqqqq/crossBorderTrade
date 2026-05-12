package com.trade.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.trade.dto.CreateOrderRequest;
import com.trade.entity.TradeOrder;
import java.util.List;

public interface OrderService extends IService<TradeOrder> {
    List<TradeOrder> listOrders(Integer status);
    TradeOrder createOrder(CreateOrderRequest request);
    TradeOrder getOrderById(Long id);
    void updateStatus(Long id, Integer status);
}
