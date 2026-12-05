package cn.hollis.curion.trade.controller;

import cn.dev33.satoken.stp.StpUtil;
import cn.hollis.curion.api.check.request.InventoryCheckRequest;
import cn.hollis.curion.api.check.response.InventoryCheckResponse;
import cn.hollis.curion.api.check.service.InventoryCheckFacadeService;
import cn.hollis.curion.api.collection.constant.GoodsSaleBizType;
import cn.hollis.curion.api.collection.request.CollectionAirDropRequest;
import cn.hollis.curion.api.collection.response.CollectionAirdropResponse;
import cn.hollis.curion.api.collection.service.CollectionManageFacadeService;
import cn.hollis.curion.api.common.constant.BizOrderType;
import cn.hollis.curion.api.common.constant.BusinessCode;
import cn.hollis.curion.api.goods.constant.GoodsEvent;
import cn.hollis.curion.api.goods.constant.GoodsType;
import cn.hollis.curion.api.goods.model.BaseGoodsVO;
import cn.hollis.curion.api.goods.request.GoodsBookRequest;
import cn.hollis.curion.api.goods.response.GoodsBookResponse;
import cn.hollis.curion.api.goods.service.GoodsFacadeService;
import cn.hollis.curion.api.inventory.request.InventoryRequest;
import cn.hollis.curion.api.inventory.service.InventoryFacadeService;
import cn.hollis.curion.api.order.OrderFacadeService;
import cn.hollis.curion.api.order.constant.TradeOrderState;
import cn.hollis.curion.api.order.model.TradeOrderVO;
import cn.hollis.curion.api.order.request.OrderCancelRequest;
import cn.hollis.curion.api.order.request.OrderCreateAndConfirmRequest;
import cn.hollis.curion.api.order.request.OrderCreateRequest;
import cn.hollis.curion.api.order.request.OrderPayRequest;
import cn.hollis.curion.api.order.request.OrderTimeoutRequest;
import cn.hollis.curion.api.order.response.OrderResponse;
import cn.hollis.curion.api.pay.model.PayOrderVO;
import cn.hollis.curion.api.pay.constant.PayChannel;
import cn.hollis.curion.api.pay.request.PayCreateRequest;
import cn.hollis.curion.api.pay.response.PayCreateResponse;
import cn.hollis.curion.api.pay.service.PayFacadeService;
import cn.hollis.curion.api.user.constant.UserType;
import cn.hollis.curion.api.user.service.UserFacadeService;
import cn.hollis.curion.base.response.SingleResponse;
import cn.hollis.curion.base.utils.RemoteCallWrapper;
import cn.hollis.curion.order.OrderException;
import cn.hollis.curion.order.sharding.id.DistributeID;
import cn.hollis.curion.order.sharding.id.WorkerIdHolder;
import cn.hollis.curion.order.validator.OrderCreateValidator;
import cn.hollis.curion.trade.application.TradeApplicationService;
import cn.hollis.curion.trade.exception.TradeErrorCode;
import cn.hollis.curion.trade.exception.TradeException;
import cn.hollis.curion.trade.param.BookParam;
import cn.hollis.curion.trade.param.BuyParam;
import cn.hollis.curion.trade.param.CancelParam;
import cn.hollis.curion.trade.param.ClaimAirDropParam;
import cn.hollis.curion.trade.param.PayParam;
import cn.hollis.curion.web.vo.Result;
import cn.hollis.turbo.stream.producer.StreamProducer;
import com.alibaba.csp.sentinel.Entry;
import com.alibaba.csp.sentinel.SphU;
import com.alibaba.csp.sentinel.annotation.SentinelResource;
import com.alibaba.csp.sentinel.slots.block.BlockException;
import com.alibaba.fastjson.JSON;
import com.google.common.util.concurrent.ThreadFactoryBuilder;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jetbrains.annotations.NotNull;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.UUID;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledThreadPoolExecutor;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.TimeUnit;

import static cn.hollis.curion.api.common.constant.CommonConstant.SEPARATOR;
import static cn.hollis.curion.api.user.constant.UserType.PLATFORM;
import static cn.hollis.curion.web.filter.TokenFilter.TOKEN_THREAD_LOCAL;

/**
 * @author Hollis
 */
@Slf4j
@RequiredArgsConstructor
@RestController
@RequestMapping("trade")
public class TradeController {

    private static final BigDecimal MIN_PAY_AMOUNT = new BigDecimal("0.01");

    private static final BigDecimal POINTS_PER_YUAN = new BigDecimal("100");

    private static ThreadFactory inventoryBypassVerifyThreadFactory = new ThreadFactoryBuilder()
            .setNameFormat("inventory-bypass-verify-pool-%d").build();

    private ScheduledExecutorService scheduler = new ScheduledThreadPoolExecutor(10, inventoryBypassVerifyThreadFactory);

    @Autowired
    private OrderFacadeService orderFacadeService;

    @Autowired
    private TradeApplicationService tradeApplicationService;

    @Autowired
    private PayFacadeService payFacadeService;

    @Autowired
    private GoodsFacadeService goodsFacadeService;

    @Autowired
    private StreamProducer streamProducer;

    @Autowired
    private InventoryFacadeService inventoryFacadeService;

    @Autowired
    private OrderCreateValidator orderValidatorChain;

    @Autowired
    private InventoryCheckFacadeService inventoryCheckFacadeService;

    @Autowired
    private UserFacadeService userFacadeService;

    @Autowired
    private CollectionManageFacadeService collectionManageFacadeService;

    /**
     * 预定
     *
     * @param
     * @return 预定id
     */
    @PostMapping("/book")
    public Result<Long> book(@Valid @RequestBody BookParam bookParam) {
        String userId = (String) StpUtil.getLoginId();

        GoodsBookRequest goodsBookRequest = new GoodsBookRequest();
        goodsBookRequest.setGoodsId(bookParam.getGoodsId());
        goodsBookRequest.setGoodsType(GoodsType.valueOf(bookParam.getGoodsType()));
        //数藏比较特殊，一个商品只能预定一次，所以这里直接用userId+goodsType+goodsId作为标识了，如果支持多次预定的话，需要在再有个活动的概念，基于活动做预约
        goodsBookRequest.setIdentifier(userId + SEPARATOR + bookParam.getGoodsType() + SEPARATOR + bookParam.getGoodsId());
        goodsBookRequest.setBuyerId(userId);
        GoodsBookResponse goodsBookResponse = RemoteCallWrapper.call(req -> goodsFacadeService.book(req), goodsBookRequest, "bookGoods");
        if (goodsBookResponse.getSuccess()) {
            return Result.success(goodsBookResponse.getBookId());
        }
        throw new TradeException(TradeErrorCode.GOODS_BOOK_FAILED);
    }

    /**
     * 下单
     * 秒杀下单，热点商品
     *
     * @param
     * @return 订单号
     */
    @PostMapping("/buy")
    @SentinelResource(value = "/trade/buy")
    public Result<String> buy(@Valid @RequestBody BuyParam buyParam) {
        try {
            OrderCreateRequest orderCreateRequest = getOrderCreateRequest(buyParam);

            OrderResponse orderResponse = RemoteCallWrapper.call(req -> orderFacadeService.create(req), orderCreateRequest, "createOrder");

            if (orderResponse.getSuccess()) {
                InventoryRequest inventoryRequest = new InventoryRequest(orderCreateRequest);
                inventoryBypassVerify(inventoryRequest);
                return Result.success(orderCreateRequest.getOrderId());
            }
        } catch (OrderException | TradeException e) {
            return Result.error(e.getErrorCode().getCode(), e.getErrorCode().getMessage());
        } catch (Exception e) {
            log.error(e.getMessage());
        }

        return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), TradeErrorCode.ORDER_CREATE_FAILED.getMessage());
    }

    /**
     * 秒杀下单（不基于inventory hint的实现），热点商品，同步创建订单
     *
     * @param
     * @return 幂等号
     */
    @PostMapping("/newBuy")
    @SentinelResource(value = "/trade/buy")
    public Result<String> newBuy(@Valid @RequestBody BuyParam buyParam) {
        OrderCreateRequest orderCreateRequest = null;

        try {
            orderCreateRequest = getOrderCreateRequest(buyParam);
            orderValidatorChain.validate(orderCreateRequest);

            //本地事务执行器：InventoryDecreaseTransactionListener  消息监听：NewBuyMsgListener or NewBuyBatchMsgListener
            boolean result = streamProducer.send("newBuy-out-0", buyParam.getGoodsType(), JSON.toJSONString(orderCreateRequest));

            if (!result) {
                throw new TradeException(TradeErrorCode.ORDER_CREATE_FAILED);
            }

            //因为不管本地事务是否成功，只要一阶段消息发成功都会返回 true，所以这里需要确认是否成功
            //因为上面是用了MQ的事务消息，Redis的库存扣减是在事务消息的本地事务中同步执行的（InventoryDecreaseTransactionListener#executeLocalTransaction），所以只要成功了，这里一定能查到
            InventoryRequest inventoryRequest = new InventoryRequest(orderCreateRequest);
            SingleResponse<String> response = inventoryFacadeService.getInventoryDecreaseLog(inventoryRequest);

            if (response.getSuccess() && response.getData() != null) {
                //再检查一下是否有回退库存的流水，如果回退过，则不需要旁路验证
                SingleResponse<String> increaseLog = inventoryFacadeService.getInventoryIncreaseLog(inventoryRequest);
                if (increaseLog.getSuccess() && increaseLog.getData() == null) {
                    inventoryBypassVerify(inventoryRequest);
                    return Result.success(orderCreateRequest.getOrderId());
                }
            }
        } catch (OrderException | TradeException e) {
            return Result.error(e.getErrorCode().getCode(), e.getErrorCode().getMessage());
        } catch (Exception e) {
            log.error(e.getMessage());
        }

        return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), TradeErrorCode.ORDER_CREATE_FAILED.getMessage());
    }

    /**
     * 秒杀下单（不基于inventory hint的实现），热点商品，同步创建订单
     *
     * @param
     * @return 幂等号
     */
    @PostMapping("/newBuyPlus")
    @SentinelResource(value = "/trade/buy")
    public Result<String> newBuyPlus(@Valid @RequestBody BuyParam buyParam) {
        try {
            OrderCreateAndConfirmRequest orderCreateAndConfirmRequest = getOrderCreateAndConfirmRequest(buyParam);
            orderValidatorChain.validate(orderCreateAndConfirmRequest);
            //本地事务执行器：OrderCreateTransactionListener  消息监听：NewBuyMsgListener or NewBuyBatchMsgListener ,
            boolean result = streamProducer.send("newBuyPlus-out-0", buyParam.getGoodsType(), JSON.toJSONString(orderCreateAndConfirmRequest));

            if (!result) {
                throw new TradeException(TradeErrorCode.ORDER_CREATE_FAILED);
            }

            //因为不管本地事务是否成功，只要一阶段消息发成功都会返回 true，所以这里需要确认是否成功
            //因为上面是用了MQ的事务消息，Redis的库存扣减是在事务消息的本地事务中同步执行的（InventoryDecreaseTransactionListener#executeLocalTransaction），所以只要成功了，这里一定能查到

            SingleResponse<TradeOrderVO> response = orderFacadeService.getTradeOrder(orderCreateAndConfirmRequest.getOrderId());

            if (response.getSuccess() && response.getData() != null && response.getData().getOrderState() == TradeOrderState.CONFIRM) {
                inventoryBypassVerify(new InventoryRequest(orderCreateAndConfirmRequest));
                return Result.success(orderCreateAndConfirmRequest.getOrderId());
            }
        } catch (OrderException | TradeException e) {
            return Result.error(e.getErrorCode().getCode(), e.getErrorCode().getMessage());
        } catch (Exception e) {
            log.error(e.getMessage());
        }

        return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), TradeErrorCode.ORDER_CREATE_FAILED.getMessage());
    }

    /**
     * 库存扣减旁路验证
     *
     * @param inventoryRequest
     */
    private void inventoryBypassVerify(InventoryRequest inventoryRequest) {
        try {
            //延迟3秒检查数据库中是否有库存扣减记录
            scheduler.schedule(() -> {
                InventoryCheckRequest inventoryCheckRequest = new InventoryCheckRequest();
                inventoryCheckRequest.setIdentifier(inventoryRequest.getIdentifier());
                inventoryCheckRequest.setGoodsType(inventoryRequest.getGoodsType());
                inventoryCheckRequest.setGoodsId(inventoryRequest.getGoodsId());
                inventoryCheckRequest.setGoodsEvent(GoodsEvent.TRY_SALE);
                inventoryCheckRequest.setChangedQuantity(inventoryRequest.getInventory());
                InventoryCheckResponse checkResponse = inventoryCheckFacadeService.check(inventoryCheckRequest);
                //核验成功,数据一致
                if (checkResponse.getSuccess() && checkResponse.getCheckResult()) {
                    //删除库存扣减流水记录
                    inventoryFacadeService.removeInventoryDecreaseLog(inventoryRequest);
                }
            }, 3, TimeUnit.SECONDS);

        } catch (Exception e) {
            //核验失败打印日志，不影响主流程，等异步任务再核对
            log.error("inventoryBypassVerify failed,", e);
        }
    }

    /**
     * 普通下单，非热点商品
     *
     * @param
     * @return 订单号
     */
    @PostMapping("/normalBuy")
    @SentinelResource(value = "/trade/normalBuy")
    public Result<String> normalBuy(@Valid @RequestBody BuyParam buyParam) {
        try {
            OrderCreateAndConfirmRequest orderCreateAndConfirmRequest = getOrderCreateAndConfirmRequest(buyParam);
            orderValidatorChain.validate(orderCreateAndConfirmRequest);
            OrderResponse orderResponse = RemoteCallWrapper.call(req -> tradeApplicationService.normalBuy(req), orderCreateAndConfirmRequest, "createOrder");

            if (orderResponse.getSuccess()) {
                //同步写redis，如果失败，不阻塞流程，靠binlog同步保障
                try {
                    InventoryRequest inventoryRequest = new InventoryRequest(orderCreateAndConfirmRequest);
                    inventoryFacadeService.decrease(inventoryRequest);
                } catch (Exception e) {
                    log.error("decrease inventory from redis failed", e);
                }

                return Result.success(orderCreateAndConfirmRequest.getOrderId());
            }
        } catch (OrderException | TradeException e) {
            return Result.error(e.getErrorCode().getCode(), e.getErrorCode().getMessage());
        } catch (Exception e) {
            log.error(e.getMessage());
        }

        throw new TradeException(TradeErrorCode.ORDER_CREATE_FAILED);
    }

    @NotNull
    private OrderCreateRequest getOrderCreateRequest(BuyParam buyParam) {
        String userId = (String) StpUtil.getLoginId();
        String orderId = DistributeID.generateWithSnowflake(BusinessCode.TRADE_ORDER, WorkerIdHolder.WORKER_ID, userId);
        //创建订单
        OrderCreateRequest orderCreateRequest = new OrderCreateRequest();
        orderCreateRequest.setOrderId(orderId);
        orderCreateRequest.setIdentifier(TOKEN_THREAD_LOCAL.get());
        orderCreateRequest.setBuyerId(userId);
        orderCreateRequest.setGoodsId(buyParam.getGoodsId());
        orderCreateRequest.setGoodsType(GoodsType.valueOf(buyParam.getGoodsType()));
        orderCreateRequest.setItemCount(buyParam.getItemCount());
        BaseGoodsVO goodsVO = goodsFacadeService.getGoods(buyParam.getGoodsId(), GoodsType.valueOf(buyParam.getGoodsType()));
        if (goodsVO == null || !goodsVO.available()) {
            throw new TradeException(TradeErrorCode.GOODS_NOT_FOR_SALE);
        }
        orderCreateRequest.setItemPrice(goodsVO.getPrice());
        orderCreateRequest.setSellerId(goodsVO.getSellerId());
        orderCreateRequest.setGoodsName(goodsVO.getGoodsName());
        orderCreateRequest.setGoodsPicUrl(goodsVO.getGoodsPicUrl());
        orderCreateRequest.setSnapshotVersion(goodsVO.getVersion());
        orderCreateRequest.setOrderAmount(orderCreateRequest.getItemPrice().multiply(new BigDecimal(orderCreateRequest.getItemCount())));
        applyPointDeduction(orderCreateRequest, buyParam.getUsedPoints());

        return orderCreateRequest;
    }

    @NotNull
    private OrderCreateAndConfirmRequest getOrderCreateAndConfirmRequest(BuyParam buyParam) {
        String userId = (String) StpUtil.getLoginId();
        String orderId = DistributeID.generateWithSnowflake(BusinessCode.TRADE_ORDER, WorkerIdHolder.WORKER_ID, userId);
        //创建订单
        OrderCreateAndConfirmRequest orderCreateAndConfirmRequest = new OrderCreateAndConfirmRequest();
        orderCreateAndConfirmRequest.setOrderId(orderId);
        orderCreateAndConfirmRequest.setIdentifier(TOKEN_THREAD_LOCAL.get());
        orderCreateAndConfirmRequest.setBuyerId(userId);
        orderCreateAndConfirmRequest.setGoodsId(buyParam.getGoodsId());
        orderCreateAndConfirmRequest.setGoodsType(GoodsType.valueOf(buyParam.getGoodsType()));
        orderCreateAndConfirmRequest.setItemCount(buyParam.getItemCount());
        BaseGoodsVO goodsVO = goodsFacadeService.getGoods(buyParam.getGoodsId(), GoodsType.valueOf(buyParam.getGoodsType()));
        if (goodsVO == null || !goodsVO.available()) {
            throw new TradeException(TradeErrorCode.GOODS_NOT_FOR_SALE);
        }
        orderCreateAndConfirmRequest.setItemPrice(goodsVO.getPrice());
        orderCreateAndConfirmRequest.setSellerId(goodsVO.getSellerId());
        orderCreateAndConfirmRequest.setGoodsName(goodsVO.getGoodsName());
        orderCreateAndConfirmRequest.setGoodsPicUrl(goodsVO.getGoodsPicUrl());
        orderCreateAndConfirmRequest.setSnapshotVersion(goodsVO.getVersion());
        orderCreateAndConfirmRequest.setOrderAmount(orderCreateAndConfirmRequest.getItemPrice().multiply(new BigDecimal(orderCreateAndConfirmRequest.getItemCount())));
        applyPointDeduction(orderCreateAndConfirmRequest, buyParam.getUsedPoints());
        orderCreateAndConfirmRequest.setOperator(UserType.PLATFORM.name());
        orderCreateAndConfirmRequest.setOperatorType(UserType.PLATFORM);
        orderCreateAndConfirmRequest.setOperateTime(new Date());
        return orderCreateAndConfirmRequest;
    }

    private void applyPointDeduction(OrderCreateRequest orderCreateRequest, Integer usedPoints) {
        orderCreateRequest.setOriginalOrderAmount(orderCreateRequest.getOrderAmount());

        if (usedPoints == null || usedPoints <= 0) {
            orderCreateRequest.setUsedPoints(0);
            orderCreateRequest.setPointDeductionAmount(BigDecimal.ZERO);
            return;
        }

        Integer availablePoints = userFacadeService.getInviteScore(orderCreateRequest.getBuyerId());
        if (availablePoints == null) {
            availablePoints = 0;
        }
        if (availablePoints < usedPoints) {
            throw new TradeException(TradeErrorCode.POINTS_NOT_ENOUGH);
        }

        BigDecimal maxDeductionAmount = orderCreateRequest.getOrderAmount().subtract(MIN_PAY_AMOUNT);
        if (maxDeductionAmount.compareTo(BigDecimal.ZERO) <= 0) {
            orderCreateRequest.setUsedPoints(0);
            orderCreateRequest.setPointDeductionAmount(BigDecimal.ZERO);
            return;
        }

        BigDecimal requestedDeductionAmount = new BigDecimal(usedPoints).divide(POINTS_PER_YUAN, 2, RoundingMode.DOWN);
        BigDecimal pointDeductionAmount = requestedDeductionAmount.min(maxDeductionAmount).setScale(2, RoundingMode.DOWN);
        int actualUsedPoints = pointDeductionAmount.multiply(POINTS_PER_YUAN).intValue();

        if (actualUsedPoints <= 0) {
            orderCreateRequest.setUsedPoints(0);
            orderCreateRequest.setPointDeductionAmount(BigDecimal.ZERO);
            return;
        }

        orderCreateRequest.setUsedPoints(actualUsedPoints);
        orderCreateRequest.setPointDeductionAmount(pointDeductionAmount);
        orderCreateRequest.setOrderAmount(orderCreateRequest.getOrderAmount().subtract(pointDeductionAmount).setScale(2, RoundingMode.DOWN));
    }

    /**
     * 认领空投
     */
    @PostMapping("/claimAirDrop")
    public Result<Boolean> claimAirDrop(@Valid @RequestBody ClaimAirDropParam param) {
        String userId = (String) StpUtil.getLoginId();

        SingleResponse<TradeOrderVO> orderResponse = orderFacadeService.getTradeOrder(param.getOrderId(), userId);
        if (!orderResponse.getSuccess() || orderResponse.getData() == null) {
            return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), "订单不存在");
        }

        TradeOrderVO tradeOrderVO = orderResponse.getData();
        if (!tradeOrderVO.getOrderState().equals(TradeOrderState.CONFIRM)) {
            return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), "订单状态不正确");
        }

        //扣减库存+激活持有藏品
        CollectionAirDropRequest airDropRequest = new CollectionAirDropRequest();
        airDropRequest.setIdentifier(tradeOrderVO.getIdentifier());
        airDropRequest.setCollectionId(Long.valueOf(tradeOrderVO.getGoodsId()));
        airDropRequest.setRecipientUserId(userId);
        airDropRequest.setQuantity(tradeOrderVO.getItemCount());
        airDropRequest.setBizType(GoodsSaleBizType.AIR_DROP);

        CollectionAirdropResponse claimResponse = collectionManageFacadeService.claimAirDrop(airDropRequest);
        if (!claimResponse.getSuccess()) {
            return Result.error(TradeErrorCode.ORDER_CREATE_FAILED.getCode(), "认领失败");
        }

        //标记订单为已支付
        OrderPayRequest payRequest = new OrderPayRequest();
        payRequest.setOrderId(tradeOrderVO.getOrderId());
        payRequest.setPayChannel(PayChannel.MOCK);
        payRequest.setAmount(tradeOrderVO.getOrderAmount());
        payRequest.setPayStreamId(UUID.randomUUID().toString());
        payRequest.setIdentifier(tradeOrderVO.getOrderId());
        payRequest.setOperator(userId);
        payRequest.setOperatorType(UserType.CUSTOMER);
        payRequest.setOperateTime(new Date());
        OrderResponse payResponse = orderFacadeService.paySuccess(payRequest);
        if (!payResponse.getSuccess()) {
            log.warn("空投认领订单支付标记失败: {}", payResponse.getResponseMessage());
        }

        return Result.success(true);
    }

    /**
      * 支付
      *
      * @param
      * @return 支付链接地址
      */
    @PostMapping("/pay")
    public Result<PayOrderVO> pay(@Valid @RequestBody PayParam payParam) {
        String userId = (String) StpUtil.getLoginId();
        SingleResponse<TradeOrderVO> singleResponse = orderFacadeService.getTradeOrder(payParam.getOrderId(), userId);

        TradeOrderVO tradeOrderVO = singleResponse.getData();

        if (tradeOrderVO == null) {
            throw new TradeException(TradeErrorCode.GOODS_NOT_EXIST);
        }

        if (tradeOrderVO.getOrderState() != TradeOrderState.CONFIRM) {
            throw new TradeException(TradeErrorCode.ORDER_IS_CANNOT_PAY);
        }

        if (tradeOrderVO.getTimeout()) {
            doAsyncTimeoutOrder(tradeOrderVO);
            throw new TradeException(TradeErrorCode.ORDER_IS_CANNOT_PAY);
        }

        if (!tradeOrderVO.getBuyerId().equals(userId)) {
            throw new TradeException(TradeErrorCode.PAY_PERMISSION_DENIED);
        }

        PayCreateRequest payCreateRequest = new PayCreateRequest();
        payCreateRequest.setOrderAmount(tradeOrderVO.getOrderAmount());
        payCreateRequest.setBizNo(tradeOrderVO.getOrderId());
        payCreateRequest.setBizType(BizOrderType.TRADE_ORDER);
        payCreateRequest.setMemo(tradeOrderVO.getGoodsName());
        payCreateRequest.setPayChannel(payParam.getPayChannel());
        payCreateRequest.setPayerId(tradeOrderVO.getBuyerId());
        payCreateRequest.setPayerType(tradeOrderVO.getBuyerType());
        payCreateRequest.setPayeeId(tradeOrderVO.getSellerId());
        payCreateRequest.setPayeeType(tradeOrderVO.getSellerType());

        PayCreateResponse payCreateResponse = RemoteCallWrapper.call(req -> payFacadeService.generatePayUrl(req), payCreateRequest, "generatePayUrl");

        if (payCreateResponse.getSuccess()) {
            PayOrderVO payOrderVO = new PayOrderVO();
            payOrderVO.setPayOrderId(payCreateResponse.getPayOrderId());
            payOrderVO.setPayUrl(payCreateResponse.getPayUrl());
            return Result.success(payOrderVO);
        }

        throw new TradeException(TradeErrorCode.PAY_CREATE_FAILED);
    }

    private void doAsyncTimeoutOrder(TradeOrderVO tradeOrderVO) {
        if (tradeOrderVO.getOrderState() != TradeOrderState.CLOSED) {
            Thread.ofVirtual().start(() -> {
                OrderTimeoutRequest cancelRequest = new OrderTimeoutRequest();
                cancelRequest.setOperatorType(PLATFORM);
                cancelRequest.setOperator(PLATFORM.getDesc());
                cancelRequest.setOrderId(tradeOrderVO.getOrderId());
                cancelRequest.setOperateTime(new Date());
                cancelRequest.setIdentifier(UUID.randomUUID().toString());
                orderFacadeService.timeout(cancelRequest);
            });
        }
    }

    /**
     * 取消订单
     *
     * @param
     * @return 是否成功
     */
    @PostMapping("/cancel")
    public Result<Boolean> cancel(@Valid @RequestBody CancelParam cancelParam) {
        String userId = (String) StpUtil.getLoginId();

        OrderCancelRequest orderCancelRequest = new OrderCancelRequest();
        orderCancelRequest.setIdentifier(cancelParam.getOrderId());
        orderCancelRequest.setOperateTime(new Date());
        orderCancelRequest.setOrderId(cancelParam.getOrderId());
        orderCancelRequest.setOperator(userId);
        orderCancelRequest.setOperatorType(UserType.CUSTOMER);

        OrderResponse orderResponse = RemoteCallWrapper.call(req -> orderFacadeService.cancel(req), orderCancelRequest, "cancelOrder");

        if (orderResponse.getSuccess()) {
            return Result.success(true);
        }

        throw new TradeException(TradeErrorCode.ORDER_CANCEL_FAILED);
    }

}
