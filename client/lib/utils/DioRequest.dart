import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/index.dart';
import '../stores/TokenManager.dart';

class ApiException implements Exception {
  final String message;
  final String? code;

  ApiException(this.message, {this.code});

  @override
  String toString() => message;
}

class DioRequest {
  final Dio _dio = Dio();

  DioRequest() {
    _dio.options
      ..baseUrl = GlobalConstants.baseUrl
      ..connectTimeout = const Duration(seconds: GlobalConstants.TIMEOUT)
      ..sendTimeout = const Duration(seconds: GlobalConstants.TIMEOUT)
      ..receiveTimeout = const Duration(seconds: GlobalConstants.TIMEOUT)
      ..contentType = Headers.jsonContentType;
    _addInterceptor();
  }

  void refreshBaseUrl() {
    _dio.options.baseUrl = GlobalConstants.baseUrl;
  }

  void _addInterceptor() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          if (tokenManager.token.isNotEmpty) {
            // 后端使用 Sa-Token，默认 token-name 为 satoken
            request.headers['satoken'] = tokenManager.token;
          }
          handler.next(request);
        },
        onError: (error, handler) {
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              type: error.type,
              response: error.response,
              message: _extractMessage(error) ?? '网络连接异常',
            ),
          );
        },
      ),
    );
  }

  String? _extractMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] != null) return data['message'].toString();
    return error.message;
  }

  Future<Map<String, dynamic>> getRaw(String url, {Map<String, dynamic>? params}) async {
    final res = await _dio.get(url, queryParameters: params);
    final data = res.data;
    if (data is Map) return data.cast<String, dynamic>();
    return <String, dynamic>{'data': data};
  }

  Future<Map<String, dynamic>> postRaw(
    String url, {
    Object? data,
    Map<String, String>? headers,
  }) async {
    final res = await _dio.post(
      url,
      data: data,
      options: headers == null ? null : Options(headers: headers),
    );
    final body = res.data;
    if (body is Map) return body.cast<String, dynamic>();
    return <String, dynamic>{'data': body};
  }

  Future<dynamic> get(String url, {Map<String, dynamic>? params}) async {
    return _unwrap(await getRaw(url, params: params));
  }

  Future<dynamic> post(
    String url, {
    Object? data,
    Map<String, String>? headers,
  }) async {
    return _unwrap(await postRaw(url, data: data, headers: headers));
  }

  dynamic _unwrap(Map<String, dynamic> body) {
    final code = body['code']?.toString();
    final success = body['success'] == true || code == 'SUCCESS' || code == '1';
    if (success) return body['data'];
    throw ApiException(
      body['message']?.toString() ?? body['msg']?.toString() ?? '请求失败',
      code: code,
    );
  }
}

/// 后端未启动或网络不可用时自动切换演示数据，保证界面可完整体验
class DemoMode {
  static final ValueNotifier<bool> notifier = ValueNotifier(false);
  static bool _manual = false;
  static bool _fallback = false;

  /// 用户手动开启的演示模式，或网络异常时的临时兜底
  static bool get enabled => _manual || _fallback;

  /// 用户是否手动开启演示模式
  static bool get manual => _manual;

  static void init(bool value) {
    _manual = value;
    _fallback = false;
    notifier.value = _manual;
  }

  static Future<void> setEnabled(bool value) async {
    _manual = value;
    if (!value) _fallback = false;
    notifier.value = enabled;
    await tokenManager.setDemo(value);
    if (!value) {
      clearDemoUrlParam();
    }
  }

  /// 网络异常时临时使用演示数据，不写入用户偏好
  static void enableFallback() {
    if (_fallback) return;
    _fallback = true;
    notifier.value = true;
  }

  /// 任意真实请求成功后自动退出临时兜底，恢复真实数据
  static void clearFallback() {
    if (!_fallback) return;
    _fallback = false;
    notifier.value = _manual;
  }

  /// 清除地址栏中的 ?demo=1，避免刷新时再次强制进入演示模式
  static void clearDemoUrlParam() {
    if (!kIsWeb) return;
    final uri = Uri.base;
    if (!uri.queryParameters.containsKey('demo')) return;
    final query = Map<String, String>.from(uri.queryParameters)..remove('demo');
    SystemNavigator.routeInformationUpdated(
      uri: uri.replace(queryParameters: query),
      replace: true,
    );
  }
}

bool isNetworkFailure(DioException e) {
  return e.response == null ||
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.unknown;
}

Future<T> apiGuard<T>(Future<T> Function() remote, T Function() demo) async {
  // 用户主动开启演示模式时才直接返回演示数据
  if (DemoMode.manual) return demo();
  try {
    final result = await remote();
    DemoMode.clearFallback();
    return result;
  } on DioException catch (e) {
    if (isNetworkFailure(e)) {
      DemoMode.enableFallback();
      return demo();
    }
    rethrow;
  }
}

// 单例
final dioRequest = DioRequest();
