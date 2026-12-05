import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';
import '../viewmodels/models.dart';

class BoxApi {
  Future<PageResult<BlindBoxModel>> boxList({
    String state = 'SUCCEED',
    String? keyword,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.boxList,
          params: {
            'state': state,
            if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, BlindBoxModel.fromJson);
      },
      () {
        var list = DemoData.blindBoxes;
        if (keyword != null && keyword.isNotEmpty) {
          final k = keyword.toLowerCase();
          list = list.where((e) => e.name.toLowerCase().contains(k)).toList();
        }
        return DemoData.page(list, currentPage, pageSize);
      },
    );
  }

  Future<BlindBoxModel> boxInfo(String boxId) {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.boxInfo, params: {'boxId': boxId});
        return BlindBoxModel.fromJson((data as Map).cast<String, dynamic>());
      },
      () => DemoData.blindBoxes.first,
    );
  }

  Future<PageResult<HeldBoxItem>> heldBoxList({
    String? keyword,
    int pageSize = 20,
    int currentPage = 1,
  }) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.heldBoxList,
          params: {
            // 后端 keyword 为 null 时 like 查询会返回空列表
            'keyword': keyword ?? '',
            'pageSize': pageSize,
            'currentPage': currentPage,
          },
        );
        return PageResult.fromJson(raw, HeldBoxItem.fromJson);
      },
      () => DemoData.page(DemoData.heldBoxes, currentPage, pageSize),
    );
  }

  Future<bool> openBlindBox(String itemId) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(HttpConstants.openBlindBox, data: {'itemId': int.tryParse(itemId) ?? itemId});
        return data != null;
      },
      () => true,
    );
  }
}

final boxApi = BoxApi();
