package cn.hollis.curion.trade.listener;

import cn.hollis.curion.api.goods.request.GoodsSaleRequest;
import cn.hollis.curion.api.goods.response.GoodsSaleResponse;
import cn.hollis.curion.api.goods.service.GoodsFacadeService;
import cn.hollis.curion.api.inventory.request.InventoryRequest;
import cn.hollis.curion.api.inventory.service.InventoryFacadeService;
import cn.hollis.curion.api.order.OrderFacadeService;
import cn.hollis.curion.api.order.constant.TradeOrderEvent;
import cn.hollis.curion.api.order.constant.TradeOrderState;
import cn.hollis.curion.api.order.model.TradeOrderVO;
import cn.hollis.curion.api.order.request.BaseOrderUpdateRequest;
import cn.hollis.curion.api.order.request.OrderCancelRequest;
import cn.hollis.curion.api.order.request.OrderTimeoutRequest;
import cn.hollis.curion.api.user.service.UserFacadeService;
import cn.hollis.curion.base.response.SingleResponse;
import cn.hollis.curion.trade.exception.TradeException;
import cn.hollis.turbo.stream.consumer.AbstractStreamConsumer;
import cn.hollis.turbo.stream.param.MessageBody;
import com.alibaba.fastjson2.JSON;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.messaging.Message;
import org.springframework.stereotype.Component;

import java.util.function.Consumer;

import static cn.hollis.curion.trade.exception.TradeErrorCode.INVENTORY_ROLLBACK_FAILED;

/**
 * 交易订单监听器
 *
 * @author hollis
 */
@Slf4j
@Component
public class TradeOrderListener extends AbstractStreamConsumer {

    @Autowired
    private InventoryFacadeService inventoryFacadeService;

    @Autowired
    private GoodsFacadeService goodsFacadeService;

    @Autowired
    private OrderFacadeService orderFacadeService;

    @Autowired
    private UserFacadeService userFacadeService;

    @Bean
    Consumer<Message<MessageBody>> orderClose() {
        return msg -> {
            String closeType = msg.getHeaders().get("CLOSE_TYPE", String.class);
            BaseOrderUpdateRequest orderUpdateRequest;
            if (TradeOrderEvent.CANCEL.name().equals(closeType)) {
                orderUpdateRequest = getMessage(msg, OrderCancelRequest.class);
            } else if (TradeOrderEvent.TIME_OUT.name().equals(closeType)) {
                orderUpdateRequest = getMessage(msg, OrderTimeoutRequest.class);
            } else {
                throw new UnsupportedOperationException("unsupported closeType " + closeType);
            }

            SingleResponse<TradeOrderVO> response;
            if (orderUpdateRequest instanceof OrderCancelRequest) {
                response = orderFacadeService.getTradeOrder(orderUpdateRequest.getOrderId(), orderUpdateRequest.getOperator());
            } else {
                response = orderFacadeService.getTradeOrder(orderUpdateRequest.getOrderId());
            }
            if (!response.getSuccess()) {
                log.error("getTradeOrder failed,orderCloseRequest:{} , orderQueryResponse : {}", JSON.toJSONString(orderUpdateRequest), JSON.toJSONString(response));
                throw new TradeException(INVENTORY_ROLLBACK_FAILED);
            }
            TradeOrderVO tradeOrderVO = response.getData();
            if (response.getData().getOrderState() != TradeOrderState.CLOSED) {
                log.error("trade order state is illegal ,orderCloseRequest:{} , tradeOrderVO : {}", JSON.toJSONString(orderUpdateRequest), JSON.toJSONString(tradeOrderVO));
                throw new TradeException(INVENTORY_ROLLBACK_FAILED);
            }

            boolean isAirdropOrder = tradeOrderVO.getOrderAmount() != null
                    && tradeOrderVO.getOrderAmount().compareTo(java.math.BigDecimal.ZERO) == 0;

            if (!isAirdropOrder) {
                GoodsSaleRequest goodsSaleRequest = new GoodsSaleRequest(tradeOrderVO);
                GoodsSaleResponse cancelSaleResult = goodsFacadeService.cancelSale(goodsSaleRequest);
                if (!cancelSaleResult.getSuccess()) {
                    log.error("cancelSale failed,orderCloseRequest:{} , collectionSaleResponse : {}", JSON.toJSONString(orderUpdateRequest), JSON.toJSONString(cancelSaleResult));
                    throw new TradeException(INVENTORY_ROLLBACK_FAILED);
                }

                InventoryRequest collectionInventoryRequest = new InventoryRequest(tradeOrderVO);
                SingleResponse<Boolean> decreaseResponse = inventoryFacadeService.increase(collectionInventoryRequest);
                if (decreaseResponse.getSuccess()) {
                    log.info("increase success,collectionInventoryRequest:{}", collectionInventoryRequest);
                } else {
                    log.error("increase inventory failed,orderCloseRequest:{} , decreaseResponse : {}", JSON.toJSONString(orderUpdateRequest), JSON.toJSONString(decreaseResponse));
                    throw new TradeException(INVENTORY_ROLLBACK_FAILED);
                }
            } else {
                log.info("airdrop order closed, skip inventory rollback, orderId:{}", tradeOrderVO.getOrderId());
            }

            refundInviteScoreIfNecessary(tradeOrderVO);
        };
    }

    private void refundInviteScoreIfNecessary(TradeOrderVO tradeOrderVO) {
        Integer usedPoints = tradeOrderVO.getUsedPoints();
        if (usedPoints == null || usedPoints <= 0) {
            return;
        }

        Boolean refundResult = userFacadeService.increaseInviteScore(tradeOrderVO.getBuyerId(), usedPoints);
        if (!Boolean.TRUE.equals(refundResult)) {
            log.error("refund invite score failed, tradeOrderVO : {}", JSON.toJSONString(tradeOrderVO));
            throw new TradeException(INVENTORY_ROLLBACK_FAILED);
        }
    }
}
