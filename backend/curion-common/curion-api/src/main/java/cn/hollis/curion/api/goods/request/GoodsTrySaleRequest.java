package cn.hollis.curion.api.goods.request;

import cn.hollis.curion.api.goods.constant.GoodsEvent;

/**
 * @param identifier
 * @param goodsId
 * @param quantity
 * @author Hollis
 */
public record GoodsTrySaleRequest(String identifier, Long goodsId, Integer quantity) {

    public GoodsEvent eventType() {
        return GoodsEvent.TRY_SALE;
    }
}
