import 'package:dio/dio.dart';

/// 서버 통신 실패. [message]는 화면(에러 배너 등)에 그대로 보여준다.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  /// 서버 에러 바디(`{timestamp, status, error, message}`)의 message를 우선 사용한다.
  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    final serverMessage = data is Map ? data['message'] : null;

    return ApiException(
      serverMessage is String && serverMessage.isNotEmpty
          ? _korean(serverMessage)
          : switch (e.type) {
              .connectionTimeout ||
              .sendTimeout ||
              .receiveTimeout => '서버 응답이 지연되고 있어요. 잠시 후 다시 시도해 주세요.',
              .connectionError => '서버에 연결할 수 없어요. 네트워크를 확인해 주세요.',
              _ => '요청을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.',
            },
      statusCode: e.response?.statusCode,
    );
  }

  /// 서버가 영어로 내려주는 인증 오류는 한국어로 바꾼다.
  static String _korean(String message) {
    const known = {
      'Invalid email or password.': '이메일 또는 비밀번호가 맞지 않아요.',
      'Student information was not found.': '학생 정보를 찾을 수 없어요.',
      'Email already exists.': '이미 가입된 이메일이에요.',
      'School email is required.': '학교 이메일을 입력해 주세요.',
      'Email is not registered.': '가입되지 않은 이메일이에요. 회원가입을 먼저 해 주세요.',
      'Email verification code not found.': '인증번호를 먼저 받아 주세요.',
      'Email verification code is invalid or expired.': '인증번호가 맞지 않거나 만료됐어요.',
      'Email sender is not configured.': '지금은 인증 메일을 보낼 수 없어요.',
      'Failed to send verification email.': '인증 메일을 보내지 못했어요.',
      'Invalid password.': '비밀번호가 맞지 않아요.',
      'Return your umbrella before withdrawing.':
          '대여 중이거나 연체 중인 우산이 있어 탈퇴할 수 없어요. 먼저 반납해 주세요.',
    };
    const banned = 'This account is banned until ';
    if (message.startsWith(banned)) {
      final until = message.substring(banned.length).replaceAll('.', '');
      return '$until까지 이용이 제한된 계정이에요.';
    }
    return known[message] ?? message;
  }

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// [DioException]을 [ApiException]으로 바꿔 던진다.
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}
