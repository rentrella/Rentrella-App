import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rentrella/core/network/api_config.dart';
import 'package:rentrella/core/network/auth_interceptor.dart';
import 'package:rentrella/core/network/token_storage.dart';

/// 서버 통신용 [Dio]를 만든다.
///
/// [onSessionExpired]: 토큰 재발급까지 실패했을 때 (로그인 화면 이동 등)
Dio createApiClient({
  required TokenStorage tokenStorage,
  String baseUrl = ApiConfig.baseUrl,
  VoidCallback? onSessionExpired,
  HttpClientAdapter? adapter,
}) {
  final options = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: ApiConfig.timeout,
    receiveTimeout: ApiConfig.timeout,
    contentType: Headers.jsonContentType,
  );

  final plainDio = Dio(options);
  final dio = Dio(options);
  if (adapter != null) {
    plainDio.httpClientAdapter = adapter;
    dio.httpClientAdapter = adapter;
  }

  dio.interceptors.add(
    AuthInterceptor(
      plainDio: plainDio,
      tokenStorage: tokenStorage,
      onSessionExpired: onSessionExpired,
    ),
  );
  // 디버그 빌드에서만: 요청이 토큰을 달고 나갔는지, 서버가 뭐라 답했는지 콘솔에 남긴다.
  // 토큰·비밀번호 값은 찍지 않는다.
  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (res, handler) {
          _log(res.requestOptions, res.statusCode, null);
          handler.next(res);
        },
        onError: (err, handler) {
          _log(
            err.requestOptions,
            err.response?.statusCode,
            err.response?.data,
          );
          handler.next(err);
        },
      ),
    );
  }
  return dio;
}

void _log(RequestOptions request, int? status, Object? body) {
  final hasToken = request.headers['Authorization'] != null;
  debugPrint(
    '[API] ${request.method} ${request.uri} -> $status '
    '(토큰 ${hasToken ? '있음' : '없음'})${body == null ? '' : ' $body'}',
  );
}
