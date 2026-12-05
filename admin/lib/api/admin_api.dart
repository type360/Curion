import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';
import '../viewmodels/models.dart';

class AdminApi {
  Future<AdminSession> login(String telephone, String password) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.login,
          data: {'telephone': telephone, 'password': password, 'rememberMe': true},
        );
        final map = (data as Map).cast<String, dynamic>();
        return AdminSession(
          userId: map['userId']?.toString() ?? '',
          token: map['token']?.toString() ?? '',
        );
      },
      () => AdminSession(userId: DemoData.admin.userId, token: 'demo-admin-token'),
    );
  }

  Future<void> logout() async {
    if (DemoMode.enabled) return;
    try {
      await dioRequest.post(HttpConstants.logout);
    } catch (_) {
      // 忽略退出异常
    }
  }

  Future<AdminUser> adminInfo() {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.adminUserInfo);
        return AdminUser.fromJson((data as Map).cast<String, dynamic>());
      },
      () => DemoData.admin,
    );
  }

  Future<PageResult<CollectionItem>> collectionList({
    String state = 'SUCCEED',
    String? keyword,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.collectionList,
          params: {
            'state': state,
            if (keyword != null && keyword.isNotEmpty) 'keyWord': keyword,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, CollectionItem.fromJson);
      },
      () {
        var list = DemoData.collections;
        if (keyword != null && keyword.trim().isNotEmpty) {
          final k = keyword.trim().toLowerCase();
          list = list.where((e) => e.name.toLowerCase().contains(k)).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<String> createCollection(Map<String, dynamic> data) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(HttpConstants.createCollection, data: data);
        return result?.toString() ?? '';
      },
      () {
        final now = DateTime.now();
        final saleTime = DateTime.tryParse(data['saleTime']?.toString() ?? '') ?? now;
        final id = '${now.millisecondsSinceEpoch % 100000}';
        final quantity = asInt(data['quantity']);
        DemoData.addCollection(
          CollectionItem(
            id: id,
            name: data['name']?.toString() ?? '未命名藏品',
            cover: data['cover']?.toString() ?? '',
            price: asDouble(data['price']),
            quantity: quantity,
            inventory: quantity,
            saleTime: saleTime,
            canBook: asInt(data['canBook']) == 1,
            bookStartTime: DateTime.tryParse(data['bookStartTime']?.toString() ?? ''),
            bookEndTime: DateTime.tryParse(data['bookEndTime']?.toString() ?? ''),
            state: saleTime.isAfter(now) ? 'WAIT_FOR_SALE' : (quantity > 0 ? 'SELLING' : 'SOLD_OUT'),
            detail: data['detail']?.toString() ?? '',
          ),
        );
        return id;
      },
    );
  }

  Future<bool> removeCollection(String collectionId) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.removeCollection,
          data: {'collectionId': int.tryParse(collectionId) ?? collectionId},
        );
        return result != null;
      },
      () {
        DemoData.removeCollection(collectionId);
        return true;
      },
    );
  }

  Future<bool> modifyInventory(String collectionId, int quantity) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.modifyInventory,
          data: {'collectionId': int.tryParse(collectionId) ?? collectionId, 'quantity': quantity},
        );
        return result != null;
      },
      () {
        DemoData.updateCollection(collectionId, inventory: quantity);
        return true;
      },
    );
  }

  Future<bool> modifyPrice(String collectionId, double price) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.modifyPrice,
          data: {'collectionId': int.tryParse(collectionId) ?? collectionId, 'price': price},
        );
        return result != null;
      },
      () {
        DemoData.updateCollection(collectionId, price: price);
        return true;
      },
    );
  }

  Future<bool> airDrop({
    required String collectionId,
    required String recipientUserId,
    required int quantity,
    String bizType = 'AIR_DROP',
  }) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.airDrop,
          data: {
            'collectionId': int.tryParse(collectionId) ?? collectionId,
            'recipientUserId': recipientUserId,
            'quantity': quantity,
            'bizType': bizType,
          },
        );
        return result != null;
      },
      () {
        DemoData.addAirDrop(
          AirDropRecord(
            collectionId: collectionId,
            recipientUserId: recipientUserId,
            quantity: quantity,
            airDropTime: DateTime.now(),
          ),
        );
        return true;
      },
    );
  }

  Future<PageResult<AirDropRecord>> airDropList({
    String? collectionId,
    String? userId,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.airDropList,
          params: {
            if (collectionId != null && collectionId.isNotEmpty) 'collectionId': collectionId,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, AirDropRecord.fromJson);
      },
      () {
        var list = DemoData.airDrops;
        if (collectionId != null && collectionId.isNotEmpty) {
          list = list.where((e) => e.collectionId == collectionId).toList();
        }
        if (userId != null && userId.isNotEmpty) {
          list = list.where((e) => e.recipientUserId == userId).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<PageResult<AdminUser>> userList({
    String state = 'ACTIVE',
    String? keyword,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.userList,
          params: {
            'state': state,
            if (keyword != null && keyword.isNotEmpty) 'keyWord': keyword,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, AdminUser.fromJson);
      },
      () {
        var list = DemoData.users.where((e) => e.state == state).toList();
        if (keyword != null && keyword.trim().isNotEmpty) {
          final k = keyword.trim().toLowerCase();
          list = list
              .where((e) => e.nickName.toLowerCase().contains(k) || e.telephone.contains(k))
              .toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<bool> freezeUser(String userId) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.freezeUser,
          queryParameters: {'userId': userId},
        );
        return result != null;
      },
      () {
        DemoData.setUserState(userId, 'FROZEN');
        return true;
      },
    );
  }

  Future<bool> unfreezeUser(String userId) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(
          HttpConstants.unfreezeUser,
          queryParameters: {'userId': userId},
        );
        return result != null;
      },
      () {
        DemoData.setUserState(userId, 'ACTIVE');
        return true;
      },
    );
  }

  Future<PageResult<BlindBoxItem>> blindBoxList({
    String state = 'SUCCEED',
    String? keyword,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.blindBoxList,
          params: {
            'state': state,
            if (keyword != null && keyword.isNotEmpty) 'keyWord': keyword,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, BlindBoxItem.fromJson);
      },
      () {
        var list = DemoData.blindBoxes;
        if (keyword != null && keyword.trim().isNotEmpty) {
          final k = keyword.trim().toLowerCase();
          list = list.where((e) => e.name.toLowerCase().contains(k)).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<String> createBlindBox(Map<String, dynamic> data) {
    return apiGuard(
      () async {
        final result = await dioRequest.post(HttpConstants.createBlindBox, data: data);
        return result?.toString() ?? '';
      },
      () {
        final now = DateTime.now();
        final saleTime = DateTime.tryParse(data['saleTime']?.toString() ?? '') ?? now;
        final id = '${now.millisecondsSinceEpoch % 100000}';
        final quantity = asInt(data['quantity']);
        DemoData.addBlindBox(
          BlindBoxItem(
            id: id,
            name: data['name']?.toString() ?? '未命名盲盒',
            cover: data['cover']?.toString() ?? '',
            detail: data['detail']?.toString() ?? '',
            price: asDouble(data['price']),
            quantity: quantity,
            inventory: quantity,
            state: saleTime.isAfter(now) ? 'WAIT_FOR_SALE' : 'SELLING',
            canBook: data['canBook'] == true,
            bookStartTime: DateTime.tryParse(data['bookStartTime']?.toString() ?? ''),
            bookEndTime: DateTime.tryParse(data['bookEndTime']?.toString() ?? ''),
          ),
        );
        return id;
      },
    );
  }
}

final adminApi = AdminApi();
