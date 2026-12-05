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
            request.headers['satoken'] = tokenManager.token;
          }
          handler.next(request);
        },
        onError: (error, handler) {
          final data = error.response?.data;
          final message = data is Map && data['message'] != null
              ? data['message'].toString()
              : error.message;
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              type: error.type,
              response: error.response,
              message: message ?? '网络连接异常',
            ),
          );
        },
      ),
    );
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
    Map<String, dynamic>? queryParameters,
  }) async {
    final res = await _dio.post(url, data: data, queryParameters: queryParameters);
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
    Map<String, dynamic>? queryParameters,
  }) async {
    return _unwrap(await postRaw(url, data: data, queryParameters: queryParameters));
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

class DemoMode {
  static final ValueNotifier<bool> notifier = ValueNotifier(false);

  static bool get enabled => notifier.value;

  static void init(bool value) {
    notifier.value = value;
  }

  static Future<void> setEnabled(bool value) async {
    notifier.value = value;
    await tokenManager.setDemo(value);
    if (!value) {
      clearDemoUrlParam();
    }
  }

  /// 网络异常时临时使用演示数据，不写入用户偏好
  static void enableFallback() {
    notifier.value = true;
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
  if (DemoMode.enabled) return demo();
  try {
    return await remote();
  } on DioException catch (e) {
    if (isNetworkFailure(e)) {
      DemoMode.enableFallback();
      return demo();
    }
    rethrow;
  }
}

final dioRequest = DioRequest();
