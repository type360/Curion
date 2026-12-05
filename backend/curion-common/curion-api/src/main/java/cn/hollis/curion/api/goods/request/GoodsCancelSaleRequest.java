package cn.hollis.curion.api.goods.request;

import cn.hollis.curion.api.goods.constant.GoodsEvent;
/**
 * 商品取消售卖请求
 *
 * @author Hollis
 */
public record GoodsCancelSaleRequest(String identifier, Long collectionId, Integer quantity) {

    public GoodsEvent eventType() {
        return GoodsEvent.CANCEL_SALE;
    }
}
