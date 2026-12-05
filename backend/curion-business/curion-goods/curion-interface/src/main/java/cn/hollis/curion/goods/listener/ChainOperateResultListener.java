package cn.hollis.curion.goods.listener;

import cn.hollis.curion.api.box.constant.BlindBoxStateEnum;
import cn.hollis.curion.api.chain.model.ChainOperateBody;
import cn.hollis.curion.api.chain.response.data.ChainResultData;
import cn.hollis.curion.api.collection.constant.CollectionStateEnum;
import cn.hollis.curion.api.goods.constant.GoodsType;
import cn.hollis.curion.api.inventory.request.InventoryRequest;
import cn.hollis.curion.api.inventory.service.InventoryFacadeService;
import cn.hollis.curion.base.response.SingleResponse;
import cn.hollis.curion.box.domain.entity.BlindBox;
import cn.hollis.curion.box.domain.service.BlindBoxService;
import cn.hollis.curion.box.exception.BlindBoxException;
import cn.hollis.curion.collection.domain.entity.Collection;
import cn.hollis.curion.collection.domain.request.HeldCollectionActiveRequest;
import cn.hollis.curion.collection.domain.service.CollectionService;
import cn.hollis.curion.collection.domain.service.impl.HeldCollectionService;
import cn.hollis.curion.collection.exception.CollectionException;
import cn.hollis.turbo.stream.consumer.AbstractStreamConsumer;
import cn.hollis.turbo.stream.param.MessageBody;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.messaging.Message;
import org.springframework.stereotype.Component;
import org.springframework.util.Assert;

import java.util.Date;
import java.util.function.Consumer;

import static cn.hollis.curion.box.exception.BlindBoxErrorCode.BLIND_BOX_INVENTORY_UPDATE_FAILED;
import static cn.hollis.curion.collection.exception.CollectionErrorCode.COLLECTION_QUERY_FAIL;

/**
 * 链操作结果监听器
 *
 * @author hollis
 */
@Slf4j
@Component
public class ChainOperateResultListener extends AbstractStreamConsumer {

    @Autowired
    private CollectionService collectionService;

    @Autowired
    private BlindBoxService blindBoxService;

    @Autowired
    private HeldCollectionService heldCollectionService;

    @Autowired
    private InventoryFacadeService inventoryFacadeService;

    @Bean
    Consumer<Message<MessageBody>> chain() {
        return msg -> {
            ChainOperateBody chainOperateBody = getMessage(msg, ChainOperateBody.class);
            //更新相关业务表
            ChainResultData chainResultData = chainOperateBody.getChainResultData();
            boolean result;
            //成功情况处理
            switch (chainOperateBody.getOperateType()) {
                case COLLECTION_CHAIN:
                    //藏品上链成功更新,只有一个txHash
                    Collection collection = collectionService.getById(chainOperateBody.getBizId());
                    if (null == collection) {
                        throw new CollectionException(COLLECTION_QUERY_FAIL);
                    }
                    //先写缓存，写成功再更新状态
                    initInventory(collection.getId().toString(), GoodsType.COLLECTION, collection.getQuantity().intValue(), collection.getId().toString());

                    //更新状态
                    collection.setState(CollectionStateEnum.SUCCEED);
                    collection.setSyncChainTime(new Date());
                    result = collectionService.updateById(collection);
                    Assert.isTrue(result, "collection chain failed");
                    break;
                case BLIND_BOX_CHAIN:
                    BlindBox blindBox = blindBoxService.queryById(Long.valueOf(chainOperateBody.getBizId()));

                    //先写缓存，写成功再更新状态
                    initInventory(blindBox.getId().toString(), GoodsType.BLIND_BOX, blindBox.getQuantity().intValue(), blindBox.getId().toString());

                    //更新状态
                    blindBox.setState(BlindBoxStateEnum.SUCCEED);
                    blindBox.setSyncChainTime(new Date());
                    result = blindBoxService.updateById(blindBox);
                    Assert.isTrue(result, "blind box chain failed");
                    break;
                case COLLECTION_MINT:
                    HeldCollectionActiveRequest request = new HeldCollectionActiveRequest();
                    request.setHeldCollectionId(chainOperateBody.getBizId());
                    request.setIdentifier(chainOperateBody.getOperateInfoId().toString());
                    request.setAssetId(chainResultData.getAssetId());
                    request.setTxHash(chainResultData.getTxHash());
                    result = heldCollectionService.active(request);
                    Assert.isTrue(result, "active held collection failed");
                    break;
                case COLLECTION_TRANSFER:
                    // 转让上链成功后激活接收方的新持有记录
                    result = heldCollectionService.activeTransferredCollection(Long.valueOf(chainOperateBody.getBizId()), chainResultData.getAssetId(), chainResultData.getTxHash());
                    Assert.isTrue(result, "collection transfer failed");
                    break;
                case COLLECTION_DESTROY:
                    // 销毁上链成功后完成状态更新
                    result = heldCollectionService.finishDestroy(Long.valueOf(chainOperateBody.getBizId()));
                    Assert.isTrue(result, "collection destroy failed");
                    break;
                default:
                    throw new IllegalStateException("Unexpected value: " + chainOperateBody.getBizType().name());

            }
        };
    }

    private void initInventory(String goodsId, GoodsType goodsType, int inventory, String identifier) {
        InventoryRequest inventoryRequest = new InventoryRequest();
        inventoryRequest.setGoodsId(goodsId);
        inventoryRequest.setGoodsType(goodsType);
        inventoryRequest.setInventory(inventory);
        inventoryRequest.setIdentifier(identifier);
        SingleResponse<Boolean> inventoryResponse = inventoryFacadeService.init(inventoryRequest);
        if (!inventoryResponse.getSuccess()) {
            throw new BlindBoxException(BLIND_BOX_INVENTORY_UPDATE_FAILED);
        }
    }

}
