package cn.hollis.curion.collection.domain.response;

import cn.hollis.curion.base.response.BaseResponse;
import cn.hollis.curion.collection.domain.entity.Collection;
import cn.hollis.curion.collection.domain.entity.HeldCollection;
import lombok.Getter;
import lombok.Setter;

/**
 * @author Hollis
 */
@Setter
@Getter
public class CollectionConfirmSaleResponse extends BaseResponse {

    private Collection collection;

    private HeldCollection heldCollection;
}
