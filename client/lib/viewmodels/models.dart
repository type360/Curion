double asDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

int asInt(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

String asString(dynamic v) => v?.toString() ?? '';

DateTime? asDate(dynamic v) {
  if (v == null) return null;
  // 业务接口可能返回毫秒时间戳，也可能返回 ISO 字符串
  if (v is num) return DateTime.fromMillisecondsSinceEpoch(v.toInt());
  final text = v.toString();
  final parsed = DateTime.tryParse(text);
  if (parsed != null) return parsed;
  final millis = int.tryParse(text);
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
}

bool asBool(dynamic v) {
  if (v is bool) return v;
  return v?.toString() == 'true';
}

class PageResult<T> {
  final List<T> list;
  final int total;
  final int page;
  final int size;

  PageResult({required this.list, required this.total, required this.page, required this.size});

  factory PageResult.fromJson(dynamic json, T Function(Map<String, dynamic>) mapper) {
    if (json is! Map) return PageResult(list: [], total: 0, page: 1, size: 10);
    final raw = json['data'];
    final list = raw is List ? raw.whereType<Map>().map((e) => mapper(e.cast<String, dynamic>())).toList() : <T>[];
    return PageResult(
      list: list,
      total: asInt(json['total']),
      page: asInt(json['page']),
      size: asInt(json['size']),
    );
  }
}

class CollectionItem {
  final String id;
  final String name;
  final String cover;
  final double price;
  final int quantity;
  final int inventory;
  final DateTime? saleTime;
  final DateTime? bookStartTime;
  final DateTime? bookEndTime;
  final bool canBook;
  final bool hasBooked;
  final String state;

  CollectionItem({
    required this.id,
    required this.name,
    required this.cover,
    required this.price,
    required this.quantity,
    required this.inventory,
    this.saleTime,
    this.bookStartTime,
    this.bookEndTime,
    required this.canBook,
    required this.hasBooked,
    required this.state,
  });

  bool get selling => state == 'SELLING';
  bool get soldOut => state == 'SOLD_OUT';
  bool get comingSoon => state == 'COMING_SOON' || state == 'WAIT_FOR_SALE';
  bool get onSale => selling || comingSoon;

  String get stateLabel {
    switch (state) {
      case 'SELLING':
        return '发售中';
      case 'SOLD_OUT':
        return '已售罄';
      case 'COMING_SOON':
        return '即将开售';
      case 'WAIT_FOR_SALE':
        return '等待开售';
      default:
        return '未开售';
    }
  }

  double get soldRatio {
    if (quantity <= 0) return 0;
    final sold = quantity - inventory;
    return (sold / quantity).clamp(0, 1).toDouble();
  }

  factory CollectionItem.fromJson(Map<String, dynamic> j) {
    return CollectionItem(
      id: asString(j['id']),
      name: asString(j['name']).isNotEmpty ? asString(j['name']) : asString(j['goodsName']),
      cover: asString(j['cover']).isNotEmpty ? asString(j['cover']) : asString(j['goodsPicUrl']),
      price: asDouble(j['price']),
      quantity: asInt(j['quantity']),
      inventory: asInt(j['inventory']).clamp(0, 1 << 30),
      saleTime: asDate(j['saleTime']),
      bookStartTime: asDate(j['bookStartTime']),
      bookEndTime: asDate(j['bookEndTime']),
      canBook: asBool(j['canBook']),
      hasBooked: asBool(j['hasBooked']),
      state: asString(j['state']).isNotEmpty ? asString(j['state']) : 'NOT_FOR_SALE',
    );
  }
}

class HeldCollectionItem {
  final String id;
  final String name;
  final String cover;
  final double purchasePrice;
  final double referencePrice;
  final String rarity;
  final String collectionId;
  final String serialNo;
  final String assetId;
  final String state;
  final DateTime? holdTime;
  final String bizNo;

  HeldCollectionItem({
    required this.id,
    required this.name,
    required this.cover,
    required this.purchasePrice,
    required this.referencePrice,
    required this.rarity,
    required this.collectionId,
    required this.serialNo,
    required this.assetId,
    required this.state,
    this.holdTime,
    required this.bizNo,
  });

  String get rarityLabel {
    switch (rarity) {
      case 'RARE':
        return '稀有';
      case 'EPIC':
        return '史诗';
      case 'LEGENDARY':
        return '传说';
      case 'UNIQUE':
        return '独特';
      case 'MYTHICAL':
        return '神话';
      default:
        return '普通';
    }
  }

  factory HeldCollectionItem.fromJson(Map<String, dynamic> j) {
    return HeldCollectionItem(
      id: asString(j['id']),
      name: asString(j['name']),
      cover: asString(j['cover']),
      purchasePrice: asDouble(j['purchasePrice']),
      referencePrice: asDouble(j['referencePrice']),
      rarity: asString(j['rarity']),
      collectionId: asString(j['collectionId']),
      serialNo: asString(j['serialNo']),
      assetId: asString(j['assetId']),
      state: asString(j['state']),
      holdTime: asDate(j['holdTime']),
      bizNo: asString(j['bizNo']),
    );
  }
}

class TradeOrderItem {
  final String orderId;
  final double orderAmount;
  final int itemCount;
  final double itemPrice;
  final String goodsId;
  final String goodsName;
  final String goodsPicUrl;
  final String orderState;
  final String payChannel;
  final bool timeout;
  final DateTime? orderConfirmedTime;
  final DateTime? payExpireTime;
  final DateTime? paySucceedTime;
  final int usedPoints;
  final double pointDeductionAmount;

  TradeOrderItem({
    required this.orderId,
    required this.orderAmount,
    required this.itemCount,
    required this.itemPrice,
    required this.goodsId,
    required this.goodsName,
    required this.goodsPicUrl,
    required this.orderState,
    required this.payChannel,
    required this.timeout,
    this.orderConfirmedTime,
    this.payExpireTime,
    this.paySucceedTime,
    required this.usedPoints,
    required this.pointDeductionAmount,
  });

  String get stateLabel {
    switch (orderState) {
      case 'CREATE':
        return '创建中';
      case 'CONFIRM':
        return '待支付';
      case 'PAID':
        return '已支付';
      case 'FINISH':
        return '已完成';
      case 'CLOSED':
        return '已关闭';
      default:
        return '未知状态';
    }
  }

  bool get canPay => orderState == 'CONFIRM' && !timeout;
  bool get canCancel => orderState == 'CONFIRM';

  factory TradeOrderItem.fromJson(Map<String, dynamic> j) {
    return TradeOrderItem(
      orderId: asString(j['orderId']),
      orderAmount: asDouble(j['orderAmount']),
      itemCount: asInt(j['itemCount']),
      itemPrice: asDouble(j['itemPrice']),
      goodsId: asString(j['goodsId']),
      goodsName: asString(j['goodsName']),
      goodsPicUrl: asString(j['goodsPicUrl']),
      orderState: asString(j['orderState']),
      payChannel: asString(j['payChannel']),
      timeout: asBool(j['timeout']),
      orderConfirmedTime: asDate(j['orderConfirmedTime']),
      payExpireTime: asDate(j['payExpireTime']),
      paySucceedTime: asDate(j['paySucceedTime']),
      usedPoints: asInt(j['usedPoints']),
      pointDeductionAmount: asDouble(j['pointDeductionAmount']),
    );
  }
}

class BlindBoxModel {
  final String id;
  final String name;
  final String cover;
  final String detail;
  final double price;
  final int inventory;
  final int quantity;
  final String state;
  final bool canBook;
  final DateTime? bookStartTime;
  final DateTime? bookEndTime;

  BlindBoxModel({
    required this.id,
    required this.name,
    required this.cover,
    required this.detail,
    required this.price,
    required this.inventory,
    required this.quantity,
    required this.state,
    required this.canBook,
    this.bookStartTime,
    this.bookEndTime,
  });

  bool get selling => state == 'SELLING';
  String get stateLabel {
    switch (state) {
      case 'SELLING':
        return '发售中';
      case 'SOLD_OUT':
        return '已售罄';
      case 'COMING_SOON':
        return '即将开售';
      case 'WAIT_FOR_SALE':
        return '等待开售';
      default:
        return '未开售';
    }
  }

  factory BlindBoxModel.fromJson(Map<String, dynamic> j) {
    return BlindBoxModel(
      id: asString(j['id']),
      name: asString(j['name']),
      cover: asString(j['cover']),
      detail: asString(j['detail']),
      price: asDouble(j['price']),
      inventory: asInt(j['inventory']),
      quantity: asInt(j['quantity']),
      state: asString(j['state']).isNotEmpty ? asString(j['state']) : 'NOT_FOR_SALE',
      canBook: asBool(j['canBook']),
      bookStartTime: asDate(j['bookStartTime']),
      bookEndTime: asDate(j['bookEndTime']),
    );
  }
}

class HeldBoxItem {
  final String id;
  final String itemId;
  final String name;
  final String cover;
  final double price;
  final DateTime? buyTime;

  HeldBoxItem({
    required this.id,
    required this.itemId,
    required this.name,
    required this.cover,
    required this.price,
    this.buyTime,
  });

  factory HeldBoxItem.fromJson(Map<String, dynamic> j) {
    return HeldBoxItem(
      id: asString(j['id']),
      itemId: asString(j['itemId']),
      name: asString(j['name']),
      cover: asString(j['cover']),
      price: asDouble(j['price']),
      buyTime: asDate(j['buyTime']),
    );
  }
}

class UserProfile {
  final String userId;
  final String nickName;
  final String profilePhotoUrl;
  final String telephone;
  final String state;
  final bool certification;
  final String userRole;
  final String inviteCode;
  final String blockChainUrl;
  final DateTime? createTime;

  UserProfile({
    required this.userId,
    required this.nickName,
    required this.profilePhotoUrl,
    required this.telephone,
    required this.state,
    required this.certification,
    required this.userRole,
    required this.inviteCode,
    required this.blockChainUrl,
    this.createTime,
  });

  String get roleLabel => userRole == 'ADMIN' ? '管理员' : '收藏家';

  String get stateLabel {
    switch (state) {
      case 'INIT':
        return '待实名';
      case 'AUTH':
        return '已实名';
      case 'ACTIVE':
        return '已激活';
      case 'FROZEN':
        return '已冻结';
      default:
        return '普通用户';
    }
  }

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    return UserProfile(
      userId: asString(j['userId']),
      nickName: asString(j['nickName']),
      profilePhotoUrl: asString(j['profilePhotoUrl']),
      telephone: asString(j['telephone']),
      state: asString(j['state']),
      certification: asBool(j['certification']),
      userRole: asString(j['userRole']),
      inviteCode: asString(j['inviteCode']),
      blockChainUrl: asString(j['blockChainUrl']),
      createTime: asDate(j['createTime']),
    );
  }
}

class InviteRankItem {
  final String nickName;
  final String inviteCode;
  final int inviteScore;

  const InviteRankItem({required this.nickName, required this.inviteCode, required this.inviteScore});

  factory InviteRankItem.fromJson(Map<String, dynamic> j) {
    return InviteRankItem(
      nickName: asString(j['nickName']),
      inviteCode: asString(j['inviteCode']),
      inviteScore: asInt(j['inviteScore']),
    );
  }
}

class PayOrderResult {
  final String payOrderId;
  final String payUrl;

  PayOrderResult({required this.payOrderId, required this.payUrl});

  factory PayOrderResult.fromJson(Map<String, dynamic> j) {
    return PayOrderResult(payOrderId: asString(j['payOrderId']), payUrl: asString(j['payUrl']));
  }
}
