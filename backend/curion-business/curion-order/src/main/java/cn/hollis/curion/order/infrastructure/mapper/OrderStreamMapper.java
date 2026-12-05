package cn.hollis.curion.order.infrastructure.mapper;

import cn.hollis.curion.order.domain.entity.TradeOrderStream;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/**
 * 订单流水Mapper
 *
 * @author hollis
 */
@Mapper
public interface OrderStreamMapper extends BaseMapper<TradeOrderStream> {

    /**
     * 根据流标识查询
     *
     * @param streamIdentifier
     * @param streamType
     * @param orderId
     * @param buyerId
     * @return
     */
    TradeOrderStream selectByIdentifier(@Param("streamIdentifier") String streamIdentifier,
                                        @Param("streamType") String streamType,
                                        @Param("orderId") String orderId,
                                        @Param("buyerId") String buyerId);
}
