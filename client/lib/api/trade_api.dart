import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';
import '../viewmodels/models.dart';

class TradeApi {
  Future<String> normalBuy({
    required String goodsId,
    String goodsType = 'COLLECTION',
    int itemCount = 1,
    int usedPoints = 0,
  }) {
    return apiGuard(
      () async {
        // 下单接口有防刷校验，需要先用商品信息换取一次性 Authorization 令牌
        final scene = goodsType == 'BLIND_BOX' ? 'buyBb' : 'buy';
        final tradeToken = await dioRequest.get(
          HttpConstants.buyToken,
          params: {'scene': scene, 'key': goodsId},
        );
        final data = await dioRequest.post(
          HttpConstants.normalBuy,
          data: {
            'goodsId': goodsId,
            'goodsType': goodsType,
            'itemCount': itemCount,
            if (usedPoints > 0) 'usedPoints': usedPoints,
          },
          headers: {'Authorization': tradeToken.toString()},
        );
        return data?.toString() ?? '';
      },
      () => 'DEMO${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  Future<int> book({required String goodsId, String goodsType = 'COLLECTION'}) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.book,
          data: {'goodsId': goodsId, 'goodsType': goodsType},
        );
        return asInt(data);
      },
      () => DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<PayOrderResult> pay(String orderId, {String payChannel = 'MOCK'}) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.pay,
          data: {'orderId': orderId, 'payChannel': payChannel},
        );
        return PayOrderResult.fromJson((data as Map).cast<String, dynamic>());
      },
      () => PayOrderResult(payOrderId: 'PAY${DateTime.now().millisecondsSinceEpoch}', payUrl: 'mock://pay'),
    );
  }

  Future<bool> cancel(String orderId) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(HttpConstants.cancelOrder, data: {'orderId': orderId});
        return data == true;
      },
      () => true,
    );
  }

  Future<PageResult<TradeOrderItem>> orderList({
    String? state,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.orderList,
          params: {
            if (state != null && state.isNotEmpty) 'state': state,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, TradeOrderItem.fromJson);
      },
      () {
        var list = DemoData.orders;
        if (state != null && state.isNotEmpty) {
          list = list.where((e) => e.orderState == state).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<TradeOrderItem> orderDetail(String orderId) {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.orderDetail, params: {'orderId': orderId});
        return TradeOrderItem.fromJson((data as Map).cast<String, dynamic>());
      },
      () => DemoData.orders.firstWhere((e) => e.orderId == orderId, orElse: () => DemoData.orders.first),
    );
  }

  /// 等待 MOCK 支付异步回调完成，订单进入已支付/已完成状态
  Future<TradeOrderItem?> waitForPaid(
    String orderId, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (DemoMode.enabled) {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return null;
    }
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final order = await orderDetail(orderId);
      if (order.orderState == 'PAID' || order.orderState == 'FINISH') {
        return order;
      }
      if (order.orderState == 'CLOSED') {
        throw ApiException('订单已关闭');
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    throw ApiException('支付结果确认中，请稍后到订单页查看');
  }

  Future<PayOrderResult> payStatus(String payOrderId) {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.payStatus, params: {'payOrderId': payOrderId});
        return PayOrderResult.fromJson((data as Map).cast<String, dynamic>());
      },
      () => PayOrderResult(payOrderId: payOrderId, payUrl: ''),
    );
  }

  Future<bool> claimAirDrop(String orderId) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(HttpConstants.claimAirDrop, data: {'orderId': orderId});
        return data == true;
      },
      () => true,
    );
  }
}

final tradeApi = TradeApi();
