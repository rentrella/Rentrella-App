import 'dart:async';

import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/core/push/push_registrar.dart';
import 'package:rentrella/feature/auth/core/data/repositories/auth_repository.dart';

/// rentrella/backend `/auth/*` 연동 구현체
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    required this._dio,
    required this._tokenStorage,
    this._push,
  });

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final PushRegistrar? _push;

  @override
  Future<bool> hasSession() async {
    final signedIn = await _tokenStorage.read() != null;
    if (signedIn) _registerPush();
    return signedIn;
  }

  /// 권한 팝업을 기다리느라 화면 전환이 막히지 않게 뒤에서 등록한다.
  void _registerPush() {
    if (_push case final push?) unawaited(push.register());
  }

  @override
  Future<void> login({
    required String email,
    required String password,
    required bool keepLoggedIn,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    await _tokenStorage.save(
      AuthTokens.fromJson(res.data!),
      persist: keepLoggedIn,
    );
    _registerPush();
  });

  @override
  Future<void> sendSignupCode({required String email}) => guardApi(
    () => _dio.post('/auth/email/signup-code', data: {'email': email}),
  );

  @override
  Future<void> signup({
    required String email,
    required String password,
    required String verificationCode,
  }) => guardApi(
    () => _dio.post(
      '/auth/signup',
      data: {
        'email': email,
        'password': password,
        'verificationCode': verificationCode,
      },
    ),
  );

  @override
  Future<void> sendVerificationCode({required String email}) => guardApi(
    () => _dio.post('/auth/email/password-reset-code', data: {'email': email}),
  );

  /// 서버에 코드만 따로 확인하는 API가 없어, 인증번호 검증은 이 요청에서 한다.
  @override
  Future<void> changePassword({
    required String email,
    required String code,
    required String password,
  }) => guardApi(
    () => _dio.post(
      '/auth/password/reset',
      data: {'email': email, 'verificationCode': code, 'newPassword': password},
    ),
  );

  /// `DELETE /auth/account`. 서버가 거절하면(비밀번호 오류, 대여·연체 중) 기기 토큰은 그대로 둔다.
  @override
  Future<void> withdraw({required String password}) async {
    await guardApi(
      () => _dio.delete('/auth/account', data: {'password': password}),
    );
    try {
      await _push?.unregister();
    } finally {
      await _tokenStorage.clear();
    }
  }

  /// 서버 로그아웃이 실패해도 기기 토큰은 지운다.
  @override
  Future<void> logout() async {
    final tokens = await _tokenStorage.read();
    try {
      if (tokens != null) {
        await _push?.unregister();
        await _dio.post(
          '/auth/logout',
          data: {'refreshToken': tokens.refreshToken},
        );
      }
    } on DioException {
      // 이미 만료된 토큰 등 — 무시
    } finally {
      await _tokenStorage.clear();
    }
  }
}
