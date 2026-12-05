package cn.hollis.curion.api.pay.response;

import cn.hollis.curion.api.pay.model.PayOrderVO;
import cn.hollis.curion.base.response.BaseResponse;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

/**
 * @author Hollis
 */
@Getter
@Setter
public class PayQueryResponse extends BaseResponse {

    private List<PayOrderVO> payOrders;
}
