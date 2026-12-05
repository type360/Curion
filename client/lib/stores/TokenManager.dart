import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/index.dart';

/// token / 服务地址 / 演示模式的本地持久化管理
class TokenManager {
  String _token = '';
  String _userId = '';
  bool _demo = false;
  SharedPreferences? _prefs;

  String get token => _token;
  String get userId => _userId;
  bool get demo => _demo;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs?.getString(GlobalConstants.TOKEN_KEY) ?? '';
    _userId = _prefs?.getString(GlobalConstants.USER_ID_KEY) ?? '';
    _demo = _prefs?.getBool(GlobalConstants.DEMO_KEY) ?? false;
    GlobalConstants.baseUrl = _prefs?.getString(GlobalConstants.BASE_URL_KEY) ?? _defaultBaseUrl();
  }

  /// Web 端根据当前页面 Host 自动选择后端网关地址，便于本机与虚拟机部署共用
  String _defaultBaseUrl() {
    if (kIsWeb && Uri.base.host.isNotEmpty) {
      return 'http://${Uri.base.host}:8081';
    }
    return GlobalConstants.DEFAULT_BASE_URL;
  }

  Future<void> setToken(String token, {String? userId}) async {
    _token = token;
    if (userId != null) _userId = userId;
    await _prefs?.setString(GlobalConstants.TOKEN_KEY, _token);
    if (userId != null) await _prefs?.setString(GlobalConstants.USER_ID_KEY, userId);
  }

  Future<void> setDemo(bool value) async {
    _demo = value;
    await _prefs?.setBool(GlobalConstants.DEMO_KEY, value);
  }

  Future<void> setBaseUrl(String url) async {
    GlobalConstants.baseUrl = url;
    await _prefs?.setString(GlobalConstants.BASE_URL_KEY, url);
  }

  Future<void> clear() async {
    _token = '';
    _userId = '';
    await _prefs?.remove(GlobalConstants.TOKEN_KEY);
    await _prefs?.remove(GlobalConstants.USER_ID_KEY);
  }
}

final tokenManager = TokenManager();
