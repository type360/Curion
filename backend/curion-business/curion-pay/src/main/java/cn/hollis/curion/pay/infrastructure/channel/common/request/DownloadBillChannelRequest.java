package cn.hollis.curion.pay.infrastructure.channel.common.request;

import cn.hollis.curion.base.request.BaseRequest;
import lombok.*;

/**
 * 账单下载参数
 *
 * @author Hollis
 * @date 2025/07/01
 */

@Setter
@Getter
@ToString
@AllArgsConstructor
@NoArgsConstructor
public class DownloadBillChannelRequest extends BaseRequest {

    /**
     * 账单token
     */
    private String token;
}
