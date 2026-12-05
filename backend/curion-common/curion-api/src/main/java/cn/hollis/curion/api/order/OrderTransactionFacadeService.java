package cn.hollis.curion.api.order;


import cn.hollis.curion.api.order.request.OrderConfirmRequest;
import cn.hollis.curion.api.order.request.OrderCreateRequest;
import cn.hollis.curion.api.order.request.OrderDiscardRequest;
import cn.hollis.curion.api.order.response.OrderResponse;

/**
 * 订单事务门面服务
 *
 * @author Hollis
 */
public interface OrderTransactionFacadeService {

    /**
     * 创建订单
     *
     * @param orderCreateRequest
     * @return
     */
    public OrderResponse tryOrder(OrderCreateRequest orderCreateRequest, String businessScene);

    /**
     * 确认订单
     *
     * @param orderConfirmRequest
     * @return
     */
    public OrderResponse confirmOrder(OrderConfirmRequest orderConfirmRequest, String businessScene);

    /**
     * 撤销订单
     *
     * @param orderDiscardRequest
     * @return
     */
    public OrderResponse cancelOrder(OrderDiscardRequest orderDiscardRequest, String businessScene);
}
