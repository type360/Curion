package cn.hollis.curion.goods.facade.service;

import cn.hollis.curion.api.box.model.BlindBoxVO;
import cn.hollis.curion.api.box.service.BlindBoxReadFacadeService;
import cn.hollis.curion.api.collection.model.CollectionVO;
import cn.hollis.curion.api.collection.service.CollectionReadFacadeService;
import cn.hollis.curion.api.goods.constant.GoodsEvent;
import cn.hollis.curion.api.goods.constant.GoodsType;
import cn.hollis.curion.api.goods.model.BaseGoodsVO;
import cn.hollis.curion.api.goods.model.GoodsStreamVO;
import cn.hollis.curion.api.goods.request.*;
import cn.hollis.curion.api.goods.response.GoodsBookResponse;
import cn.hollis.curion.api.goods.response.GoodsSaleResponse;
import cn.hollis.curion.api.goods.service.GoodsFacadeService;
import cn.hollis.curion.base.response.SingleResponse;
import cn.hollis.curion.box.domain.entity.BlindBoxInventoryStream;
import cn.hollis.curion.box.domain.request.BlindBoxAssignRequest;
import cn.hollis.curion.box.domain.service.BlindBoxService;
import cn.hollis.curion.box.infrastructure.mapper.BlindBoxInventoryStreamMapper;
import cn.hollis.curion.collection.domain.entity.CollectionInventoryStream;
import cn.hollis.curion.collection.domain.entity.HeldCollection;
import cn.hollis.curion.collection.domain.request.HeldCollectionCreateRequest;
import cn.hollis.curion.collection.domain.service.CollectionService;
import cn.hollis.curion.collection.domain.service.impl.HeldCollectionService;
import cn.hollis.curion.collection.infrastructure.mapper.CollectionInventoryStreamMapper;
import cn.hollis.curion.goods.entity.convertor.GoodsStreamConvertor;
import cn.hollis.curion.goods.service.GoodsBookService;
import cn.hollis.curion.goods.service.HotGoodsService;
import cn.hollis.curion.rpc.facade.Facade;
import com.alibaba.csp.sentinel.EntryType;
import com.alibaba.csp.sentinel.SphO;
import lombok.extern.slf4j.Slf4j;
import org.apache.dubbo.config.annotation.DubboService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.List;

/**
 * 商品聚合服务
 *
 * @author Hollis
 */
@DubboService(version = "1.0.0")
@Slf4j
public class GoodsFacadeServiceImpl implements GoodsFacadeService {

    private static final String ERROR_CODE_UNSUPPORTED_GOODS_TYPE = "UNSUPPORTED_GOODS_TYPE";

    @Autowired
    private CollectionService collectionService;

    @Autowired
    private BlindBoxService blindBoxService;

    @Autowired
    private CollectionReadFacadeService collectionReadFacadeService;

    @Autowired
    private CollectionInventoryStreamMapper collectionInventoryStreamMapper;

    @Autowired
    private BlindBoxInventoryStreamMapper blindBoxInventoryStreamMapper;

    @Autowired
    private BlindBoxReadFacadeService blindBoxReadFacadeService;

    @Autowired
    private GoodsBookService goodsBookService;

    @Autowired
    private HotGoodsService hotGoodsService;

    @Autowired
    private HeldCollectionService heldCollectionService;

    @Override
    public BaseGoodsVO getGoods(String goodsId, GoodsType goodsType) {
        return switch (goodsType) {
            case COLLECTION -> {
                SingleResponse<CollectionVO> response = collectionReadFacadeService.queryById(Long.valueOf(goodsId));
                if (response.getSuccess()) {
                    yield response.getData();
                }
                yield null;
            }

            case BLIND_BOX -> {
                SingleResponse<BlindBoxVO> response = blindBoxReadFacadeService.queryById(Long.valueOf(goodsId));
                if (response.getSuccess()) {
                    yield response.getData();
                }
                yield null;
            }
            default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
        };
    }

    @Override
    public GoodsStreamVO getGoodsInventoryStream(String goodsId, GoodsType goodsType, GoodsEvent goodsEvent, String identifier) {
        return switch (goodsType) {
            case COLLECTION -> {
                CollectionInventoryStream collectionInventoryStream = collectionInventoryStreamMapper.selectByIdentifier(identifier, goodsEvent.name(), Long.valueOf(goodsId));

                yield GoodsStreamConvertor.INSTANCE.mapToVo(collectionInventoryStream);
            }

            case BLIND_BOX -> {
                BlindBoxInventoryStream blindBoxInventoryStream = blindBoxInventoryStreamMapper.selectByIdentifier(identifier, goodsEvent.name(), Long.valueOf(goodsId));
                yield GoodsStreamConvertor.INSTANCE.mapToVo(blindBoxInventoryStream);
            }
            default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
        };
    }

    @Override
    public GoodsSaleResponse sale(GoodsSaleRequest request) {
        GoodsSaleResponse response = new GoodsSaleResponse();
        if (SphO.entry("GOODS_SALE", EntryType.IN, 1, request.getGoodsId() + "_" + request.getGoodsType())) {
            try {
                GoodsTrySaleRequest goodsTrySaleRequest = new GoodsTrySaleRequest(request.getIdentifier(), request.getGoodsId(), request.getQuantity());
                GoodsType goodsType = GoodsType.valueOf(request.getGoodsType());

                Boolean trySaleResult = switch (goodsType) {
                    case BLIND_BOX -> blindBoxService.sale(goodsTrySaleRequest);
                    case COLLECTION -> collectionService.sale(goodsTrySaleRequest);
                    default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
                };
                response.setSuccess(trySaleResult);
                return response;
            } finally {
                SphO.exit();
            }
        } else {
            log.warn("GOODS_SALE 触发限流...");
            response.setSuccess(false);
            return response;
        }
    }

    @Override
    public GoodsSaleResponse saleWithoutHint(GoodsSaleRequest request) {
        GoodsSaleResponse response = new GoodsSaleResponse();
        if (SphO.entry("GOODS_SALE", EntryType.IN, 1, request.getGoodsId() + "_" + request.getGoodsType())) {
            try {
                GoodsTrySaleRequest collectionTrySaleRequest = new GoodsTrySaleRequest(request.getIdentifier(), request.getGoodsId(), request.getQuantity());

                GoodsType goodsType = GoodsType.valueOf(request.getGoodsType());

                Boolean trySaleResult = switch (goodsType) {
                    case BLIND_BOX -> blindBoxService.saleWithoutHint(collectionTrySaleRequest);
                    case COLLECTION -> collectionService.saleWithoutHint(collectionTrySaleRequest);
                    default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
                };
                response.setSuccess(trySaleResult);
                return response;
            } finally {
                SphO.exit();
            }
        } else {
            log.warn("GOODS_SALE 触发限流...");
            response.setSuccess(false);
            return response;
        }
    }


    @Override
    @Deprecated
    @SuppressWarnings("deprecation")
    public GoodsSaleResponse confirmSale(GoodsSaleRequest request) {
        GoodsConfirmSaleRequest confirmSaleRequest = new GoodsConfirmSaleRequest(request.getIdentifier(), request.getGoodsId(), request.getQuantity(), request.getBizNo(), request.getBizType(), request.getUserId(), request.getName(), request.getCover(), request.getPurchasePrice());

        GoodsType goodsType = GoodsType.valueOf(request.getGoodsType());

        return switch (goodsType) {
            case BLIND_BOX -> blindBoxService.confirmSale(confirmSaleRequest);
            case COLLECTION -> collectionService.confirmSale(confirmSaleRequest);
            default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
        };
    }

    @Override
    public GoodsSaleResponse paySuccess(GoodsSaleRequest request) {
        GoodsSaleResponse response = new GoodsSaleResponse();
        GoodsType goodsType = GoodsType.valueOf(request.getGoodsType());

        return switch (goodsType) {
            case BLIND_BOX -> {
                BlindBoxAssignRequest blindBoxAssignRequest = new BlindBoxAssignRequest();
                blindBoxAssignRequest.setBlindBoxId(request.getGoodsId());
                blindBoxAssignRequest.setUserId(request.getUserId());
                blindBoxAssignRequest.setOrderId(request.getBizNo());
                blindBoxService.assign(blindBoxAssignRequest);
                response.setSuccess(true);
                yield response;
            }
            case COLLECTION -> {
                HeldCollectionCreateRequest heldCollectionCreateRequest = new HeldCollectionCreateRequest();
                BeanUtils.copyProperties(request, heldCollectionCreateRequest);
                heldCollectionCreateRequest.setReferencePrice(request.getPurchasePrice());
                heldCollectionCreateRequest.setSerialNoBaseId(request.getGoodsId().toString());

                HeldCollection heldCollection = heldCollectionService.create(heldCollectionCreateRequest);
                response.setSuccess(true);
                response.setHeldCollectionId(heldCollection.getId());
                yield response;
            }
            default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
        };
    }

    @Override
    public GoodsSaleResponse cancelSale(GoodsSaleRequest request) {
        GoodsCancelSaleRequest goodsCancelSaleRequest = new GoodsCancelSaleRequest(request.getIdentifier(), request.getGoodsId(), request.getQuantity());

        GoodsType goodsType = GoodsType.valueOf(request.getGoodsType());

        Boolean result = switch (goodsType) {
            case BLIND_BOX -> blindBoxService.cancel(goodsCancelSaleRequest);
            case COLLECTION -> collectionService.cancel(goodsCancelSaleRequest);
            default -> throw new UnsupportedOperationException(ERROR_CODE_UNSUPPORTED_GOODS_TYPE);
        };

        GoodsSaleResponse response = new GoodsSaleResponse();
        response.setSuccess(result);
        return response;
    }

    @Override
    @Facade
    public GoodsBookResponse book(GoodsBookRequest request) {
        BaseGoodsVO goodsVO = this.getGoods(request.getGoodsId(), request.getGoodsType());
        if (goodsVO.canBookNow()) {
            return goodsBookService.book(request);
        }
        throw new RuntimeException("GOODS_CAN_NOT_BOOK_NOW");
    }

    @Override
    @Facade
    public Boolean isGoodsBooked(String goodsId, GoodsType goodsType, String buyerId) {
        return goodsBookService.isBooked(goodsId, goodsType, buyerId);
    }

    @Override
    @Facade
    public Boolean addHotGoods(String goodsId, String goodsType) {
        hotGoodsService.addHotGoods(goodsId, goodsType);
        //不抛异常就视为成功
        return true;
    }

    @Override
    @Facade
    public Boolean isHotGoods(String goodsId, String goodsType) {
        return hotGoodsService.isHotGoods(goodsId, goodsType);
    }

    @Override
    @Facade
    public List<String> getHotGoods(String goodsType) {
        return hotGoodsService.getHotGoods(goodsType);
    }
}
