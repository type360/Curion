package cn.hollis.curion.api.goods.request;

import cn.hollis.curion.api.goods.constant.GoodsEvent;

/**
 * @author Hollis
 * @param identifier
 * @param goodsId
 * @param quantity
 */
public record GoodsUnfreezeAndSaleRequest(String identifier, Long goodsId, Integer quantity) {

    public GoodsEvent eventType() {
        return GoodsEvent.UNFREEZE_AND_SALE;
    }
}
