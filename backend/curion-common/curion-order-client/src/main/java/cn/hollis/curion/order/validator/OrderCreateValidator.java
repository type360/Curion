package cn.hollis.curion.order.validator;

import cn.hollis.curion.api.order.request.OrderCreateRequest;
import cn.hollis.curion.order.OrderException;

/**
 * 订单校验
 *
 * @author Hollis
 */
public interface OrderCreateValidator {
    /**
     * 设置下一个校验器
     *
     * @param nextValidator
     */
    public void setNext(OrderCreateValidator nextValidator);

    /**
     * 返回下一个校验器
     *
     * @return
     */
    public OrderCreateValidator getNext();

    /**
     * 校验
     *
     * @param request
     * @throws OrderException 订单异常
     */
    public void validate(OrderCreateRequest request) throws OrderException;
}
