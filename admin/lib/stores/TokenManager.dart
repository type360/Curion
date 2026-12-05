import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/index.dart';

class TokenManager {
  String _token = '';
  String _userId = '';
  bool _demo = false;
  int _currentTab = 0;
  SharedPreferences? _prefs;

  String get token => _token;
  String get userId => _userId;
  bool get demo => _demo;
  int get currentTab => _currentTab;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs?.getString(GlobalConstants.TOKEN_KEY) ?? '';
    _userId = _prefs?.getString(GlobalConstants.USER_ID_KEY) ?? '';
    _demo = _prefs?.getBool(GlobalConstants.DEMO_KEY) ?? false;
    _currentTab = _prefs?.getInt(GlobalConstants.CURRENT_TAB_KEY) ?? 0;
    GlobalConstants.baseUrl = _prefs?.getString(GlobalConstants.BASE_URL_KEY) ?? _defaultBaseUrl();
  }

  Future<void> setCurrentTab(int index) async {
    _currentTab = index;
    await _prefs?.setInt(GlobalConstants.CURRENT_TAB_KEY, index);
  }

  /// Web 端根据当前页面 Host 自动选择管理服务地址，便于本机与虚拟机部署共用
  String _defaultBaseUrl() {
    if (kIsWeb && Uri.base.host.isNotEmpty) {
      return 'http://${Uri.base.host}:9001';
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
    _currentTab = 0;
    await _prefs?.remove(GlobalConstants.TOKEN_KEY);
    await _prefs?.remove(GlobalConstants.USER_ID_KEY);
    await _prefs?.remove(GlobalConstants.CURRENT_TAB_KEY);
  }
}

final tokenManager = TokenManager();
