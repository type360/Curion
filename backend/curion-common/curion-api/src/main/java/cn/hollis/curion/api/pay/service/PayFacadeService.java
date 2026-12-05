package cn.hollis.curion.api.pay.service;

import cn.hollis.curion.api.pay.model.PayOrderVO;
import cn.hollis.curion.api.pay.request.PayCreateRequest;
import cn.hollis.curion.api.pay.request.PayQueryRequest;
import cn.hollis.curion.api.pay.response.PayCreateResponse;
import cn.hollis.curion.api.pay.response.PayQueryResponse;
import cn.hollis.curion.base.response.MultiResponse;
import cn.hollis.curion.base.response.SingleResponse;

/**
 * @author Hollis
 */
public interface PayFacadeService {

    /**
     * 生成支付链接
     *
     * @param payCreateRequest
     * @return
     */
    public PayCreateResponse generatePayUrl(PayCreateRequest payCreateRequest);

    /**
     * 查询支付订单
     *
     * @param payQueryRequest
     * @return
     */
    public MultiResponse<PayOrderVO> queryPayOrders(PayQueryRequest payQueryRequest);

    /**
     * 查询支付订单
     *
     * @param payOrderId
     * @return
     */
    public SingleResponse<PayOrderVO> queryPayOrder(String payOrderId);

    /**
     * 查询支付订单
     *
     * @param payOrderId
     * @param payerId
     * @return
     */
    public SingleResponse<PayOrderVO> queryPayOrder(String payOrderId, String payerId);


}
