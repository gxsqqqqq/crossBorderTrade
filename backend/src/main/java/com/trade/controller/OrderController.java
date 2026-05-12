package com.trade.controller;

import com.trade.dto.ApiResult;
import com.trade.dto.CreateOrderRequest;
import com.trade.entity.TradeOrder;
import com.trade.service.OrderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
@CrossOrigin(origins = "*")
public class OrderController {

    @Autowired
    private OrderService orderService;

    @GetMapping
    public ApiResult<List<TradeOrder>> listOrders(
            @RequestParam(required = false) Integer status) {
        List<TradeOrder> list = orderService.listOrders(status);
        return ApiResult.success(list);
    }

    @PostMapping
    public ApiResult<TradeOrder> createOrder(@RequestBody CreateOrderRequest request) {
        if (!StringUtils.hasText(request.getBuyerName())
                || !StringUtils.hasText(request.getSellerName())
                || !StringUtils.hasText(request.getGoodsDesc())
                || request.getAmount() == null || request.getAmount() <= 0) {
            return ApiResult.error(400, "参数不合法");
        }
        try {
            TradeOrder order = orderService.createOrder(request);
            return ApiResult.success(order);
        } catch (Exception e) {
            return ApiResult.error("创建失败: " + e.getMessage());
        }
    }

    @GetMapping("/{id}")
    public ApiResult<TradeOrder> getOrderById(@PathVariable Long id) {
        TradeOrder order = orderService.getOrderById(id);
        if (order == null) {
            return ApiResult.error(404, "订单不存在");
        }
        return ApiResult.success(order);
    }

    @PutMapping("/{id}/status")
    public ApiResult<Void> updateStatus(@PathVariable Long id,
                                        @RequestParam Integer status) {
        try {
            orderService.updateStatus(id, status);
            return ApiResult.success();
        } catch (Exception e) {
            return ApiResult.error("更新失败: " + e.getMessage());
        }
    }
}
