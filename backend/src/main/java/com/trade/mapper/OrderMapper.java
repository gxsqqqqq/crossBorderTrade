package com.trade.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.trade.entity.TradeOrder;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface OrderMapper extends BaseMapper<TradeOrder> {

    List<TradeOrder> selectByStatus(@Param("status") Integer status);

    int updateStatusById(@Param("id") Long id,
                         @Param("status") Integer status,
                         @Param("txHash") String txHash);
}