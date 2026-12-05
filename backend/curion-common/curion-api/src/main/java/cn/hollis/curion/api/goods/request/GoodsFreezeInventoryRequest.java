package cn.hollis.curion.api.goods.request;

import cn.hollis.curion.api.goods.constant.GoodsEvent;

/**
 * 冻结库存
 * @param identifier
 * @param goodsId
 * @param quantity
 *
 * @author Hollis
 */
public record GoodsFreezeInventoryRequest(String identifier, Long goodsId, Integer quantity) {

    public GoodsEvent eventType() {
        return GoodsEvent.FREEZE_INVENTORY;
    }
}
