package cn.hollis.curion.order.domain.listener.event;

import cn.hollis.curion.api.order.request.BaseOrderRequest;
import org.springframework.context.ApplicationEvent;

/**
 * @author Hollis
 */
public class OrderTimeoutEvent extends ApplicationEvent {

    public OrderTimeoutEvent(BaseOrderRequest baseOrderRequest) {
        super(baseOrderRequest);
    }
}
