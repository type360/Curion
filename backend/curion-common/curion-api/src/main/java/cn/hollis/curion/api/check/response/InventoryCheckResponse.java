package cn.hollis.curion.api.check.response;

import cn.hollis.curion.base.response.BaseResponse;
import lombok.Getter;
import lombok.Setter;

/**
 * @author Hollis
 */
@Getter
@Setter
public class InventoryCheckResponse extends BaseResponse {

    /**
     * 核对结果
     */
    private Boolean checkResult;
}