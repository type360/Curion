import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';
import '../viewmodels/models.dart';

class CollectionApi {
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
            if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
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

  Future<CollectionItem> collectionInfo(String id) {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.collectionInfo, params: {'collectionId': id});
        return CollectionItem.fromJson((data as Map).cast<String, dynamic>());
      },
      () => DemoData.collections.firstWhere((e) => e.id == id, orElse: () => DemoData.collections.first),
    );
  }

  Future<PageResult<HeldCollectionItem>> heldCollectionList({
    String? keyword,
    String state = 'ACTIVED',
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.heldCollectionList,
          params: {
            // 后端对 keyword 为 null 的 like 查询存在兼容问题，这里始终传空串
            'keyword': keyword ?? '',
            'state': state,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, HeldCollectionItem.fromJson);
      },
      () {
        var list = DemoData.heldCollections;
        if (keyword != null && keyword.trim().isNotEmpty) {
          final k = keyword.trim().toLowerCase();
          list = list.where((e) => e.name.toLowerCase().contains(k)).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<int> heldCollectionCount() {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.heldCollectionCount);
        return asInt(data);
      },
      () => DemoData.heldCollections.length,
    );
  }

  Future<bool> destroy(String heldCollectionId) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(HttpConstants.destroyCollection, data: {'heldCollectionId': heldCollectionId});
        return data == true;
      },
      () => true,
    );
  }

  Future<bool> transfer(String heldCollectionId, String recipientUserId) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.transferCollection,
          data: {'heldCollectionId': heldCollectionId, 'recipientUserId': recipientUserId},
        );
        return data == true;
      },
      () => true,
    );
  }
}

final collectionApi = CollectionApi();
