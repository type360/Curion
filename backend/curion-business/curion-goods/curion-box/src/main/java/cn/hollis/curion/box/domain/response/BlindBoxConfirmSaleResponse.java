package cn.hollis.curion.box.domain.response;

import cn.hollis.curion.base.response.BaseResponse;
import cn.hollis.curion.box.domain.entity.BlindBox;
import cn.hollis.curion.box.domain.entity.BlindBoxItem;
import lombok.Getter;
import lombok.Setter;

/**
 * @author Hollis
 */
@Setter
@Getter
public class BlindBoxConfirmSaleResponse extends BaseResponse {

    private BlindBox blindBox;

    private BlindBoxItem blindBoxItem;
}
