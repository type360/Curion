import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';
import '../viewmodels/models.dart';

class UserApi {
  Future<UserProfile> getUserInfo() {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.getUserInfo);
        return UserProfile.fromJson((data as Map).cast<String, dynamic>());
      },
      () => DemoData.user,
    );
  }

  Future<bool> modifyNickName(String nickName) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(HttpConstants.modifyNickName, data: {'nickName': nickName});
        return data == true;
      },
      () => true,
    );
  }

  Future<bool> modifyPassword(String oldPassword, String newPassword) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.modifyPassword,
          data: {'oldPassword': oldPassword, 'newPassword': newPassword},
        );
        return data == true;
      },
      () => true,
    );
  }

  Future<bool> auth(String realName, String idCard) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.userAuth,
          data: {'realName': realName, 'idCard': idCard},
        );
        return data == true;
      },
      () => true,
    );
  }

  Future<int> myScore() {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.inviteMyScore);
        return asInt(data);
      },
      () => 1260,
    );
  }

  Future<int> myRank() {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.inviteMyRank);
        return asInt(data);
      },
      () => 12,
    );
  }

  Future<List<InviteRankItem>> topN({int topN = 20}) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(HttpConstants.inviteTopN, params: {'topN': topN});
        final data = raw['data'];
        if (data is List) {
          return data
              .whereType<Map>()
              .map((e) => InviteRankItem.fromJson(e.cast<String, dynamic>()))
              .toList();
        }
        return <InviteRankItem>[];
      },
      () => DemoData.inviteRanks,
    );
  }

  Future<PageResult<UserProfile>> inviteList({int currentPage = 1}) {
    return apiGuard(
      () async {
        final raw = await dioRequest.getRaw(
          HttpConstants.inviteList,
          params: {'currentPage': currentPage},
        );
        return PageResult.fromJson(raw, UserProfile.fromJson);
      },
      () => DemoData.page(
        [
          DemoData.user,
          DemoData.user,
        ],
        currentPage,
        20,
      ),
    );
  }
}

final userApi = UserApi();
