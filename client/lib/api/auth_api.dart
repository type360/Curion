import 'package:dio/dio.dart';

import '../constants/index.dart';
import '../utils/DemoData.dart';
import '../utils/DioRequest.dart';

class LoginResult {
  final String userId;
  final String token;

  LoginResult({required this.userId, required this.token});
}

class AuthApi {
  Future<bool> sendCaptcha(String telephone) {
    return apiGuard(
      () async {
        final data = await dioRequest.get(HttpConstants.sendCaptcha, params: {'telephone': telephone});
        return data == true;
      },
      () => true,
    );
  }

  Future<LoginResult> login({
    required String telephone,
    required String captcha,
    String? inviteCode,
    bool rememberMe = true,
  }) {
    return apiGuard(
      () async {
        final data = await dioRequest.post(
          HttpConstants.login,
          data: {
            'telephone': telephone,
            'captcha': captcha,
            if (inviteCode != null && inviteCode.isNotEmpty) 'inviteCode': inviteCode,
            'rememberMe': rememberMe,
          },
        );
        final map = (data as Map).cast<String, dynamic>();
        return LoginResult(
          userId: map['userId']?.toString() ?? '',
          token: map['token']?.toString() ?? '',
        );
      },
      () => LoginResult(userId: DemoData.user.userId, token: 'demo-token'),
    );
  }

  Future<void> logout() async {
    if (DemoMode.enabled) return;
    try {
      await dioRequest.post(HttpConstants.logout);
    } on DioException {
      // 退出登录失败不影响本地清理
    }
  }
}

final authApi = AuthApi();
