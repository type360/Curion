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
  if (v is num) return DateTime.fromMillisecondsSinceEpoch(v.toInt());
  final text = v.toString();
  final parsed = DateTime.tryParse(text);
  if (parsed != null) return parsed;
  final millis = int.tryParse(text);
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
}

bool asBool(dynamic v) => v is bool ? v : v?.toString() == 'true';

class PageResult<T> {
  final List<T> list;
  final int total;
  final int page;
  final int size;

  PageResult({required this.list, required this.total, required this.page, required this.size});

  factory PageResult.fromJson(dynamic json, T Function(Map<String, dynamic>) mapper) {
    if (json is! Map) return PageResult(list: [], total: 0, page: 1, size: 10);
    final raw = json['data'];
    final list = raw is List
        ? raw.whereType<Map>().map((e) => mapper(e.cast<String, dynamic>())).toList()
        : <T>[];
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
  final String state;
  final String detail;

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
    required this.state,
    required this.detail,
  });

  bool get selling => state == 'SELLING';
  bool get soldOut => state == 'SOLD_OUT';
  bool get comingSoon => state == 'COMING_SOON' || state == 'WAIT_FOR_SALE';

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

  factory CollectionItem.fromJson(Map<String, dynamic> j) {
    return CollectionItem(
      id: asString(j['id']),
      name: asString(j['name']),
      cover: asString(j['cover']),
      price: asDouble(j['price']),
      quantity: asInt(j['quantity']),
      inventory: asInt(j['inventory']),
      saleTime: asDate(j['saleTime']),
      bookStartTime: asDate(j['bookStartTime']),
      bookEndTime: asDate(j['bookEndTime']),
      canBook: asBool(j['canBook']),
      state: asString(j['state']).isNotEmpty ? asString(j['state']) : 'NOT_FOR_SALE',
      detail: asString(j['detail']),
    );
  }
}

class AdminUser {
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

  AdminUser({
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

  bool get frozen => state == 'FROZEN';

  String get stateLabel {
    switch (state) {
      case 'INIT':
        return '待实名';
      case 'AUTH':
        return '已实名';
      case 'ACTIVE':
        return '正常';
      case 'FROZEN':
        return '已冻结';
      default:
        return state.isEmpty ? '未知' : state;
    }
  }

  String get roleLabel => userRole == 'ADMIN' ? '管理员' : '普通用户';

  factory AdminUser.fromJson(Map<String, dynamic> j) {
    return AdminUser(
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

class BlindBoxItem {
  final String id;
  final String name;
  final String cover;
  final String detail;
  final double price;
  final int quantity;
  final int inventory;
  final String state;
  final bool canBook;
  final DateTime? saleTime;
  final DateTime? bookStartTime;
  final DateTime? bookEndTime;

  BlindBoxItem({
    required this.id,
    required this.name,
    required this.cover,
    required this.detail,
    required this.price,
    required this.quantity,
    required this.inventory,
    required this.state,
    required this.canBook,
    this.saleTime,
    this.bookStartTime,
    this.bookEndTime,
  });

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

  factory BlindBoxItem.fromJson(Map<String, dynamic> j) {
    return BlindBoxItem(
      id: asString(j['id']),
      name: asString(j['name']),
      cover: asString(j['cover']),
      detail: asString(j['detail']),
      price: asDouble(j['price']),
      quantity: asInt(j['quantity']),
      inventory: asInt(j['inventory']),
      state: asString(j['state']).isNotEmpty ? asString(j['state']) : 'NOT_FOR_SALE',
      canBook: asBool(j['canBook']),
      saleTime: asDate(j['saleTime']),
      bookStartTime: asDate(j['bookStartTime']),
      bookEndTime: asDate(j['bookEndTime']),
    );
  }
}

class AirDropRecord {
  final String collectionId;
  final String recipientUserId;
  final int quantity;
  final DateTime? airDropTime;

  AirDropRecord({
    required this.collectionId,
    required this.recipientUserId,
    required this.quantity,
    this.airDropTime,
  });

  factory AirDropRecord.fromJson(Map<String, dynamic> j) {
    return AirDropRecord(
      collectionId: asString(j['collectionId']),
      recipientUserId: asString(j['recipientUserId']),
      quantity: asInt(j['quantity']),
      airDropTime: asDate(j['airDropTime']),
    );
  }
}

class AdminSession {
  final String userId;
  final String token;

  AdminSession({required this.userId, required this.token});
}
