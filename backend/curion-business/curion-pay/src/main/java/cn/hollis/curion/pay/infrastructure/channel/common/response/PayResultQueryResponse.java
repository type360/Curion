package cn.hollis.curion.pay.infrastructure.channel.common.response;

import cn.hollis.curion.base.response.BaseResponse;
import cn.hollis.curion.pay.infrastructure.channel.wechat.entity.WxPayNotifyEntity;
import lombok.Getter;
import lombok.Setter;

/**
 * @author wswyb001
 */
@Setter
@Getter
public class PayResultQueryResponse extends BaseResponse {
    protected WxPayNotifyEntity wxPayNotifyEntity;
}
