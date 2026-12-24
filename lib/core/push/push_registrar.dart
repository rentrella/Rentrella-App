import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';

/// 앱이 열려 있을 때 도착한 푸시의 내용. (이때는 시스템이 알림을 띄우지 않는다)
class ForegroundPush {
  const ForegroundPush({this.title, this.body});

  final String? title;
  final String? body;
}

final _foregroundPushes = StreamController<ForegroundPush>.broadcast();

/// 앱이 열려 있을 때 도착한 푸시. 화면에서 직접 안내를 보여준다.
Stream<ForegroundPush> get foregroundPushes => _foregroundPushes.stream;

/// 눌러서 연 푸시가 가리키는 곳. [history]가 있으면 문의·신고 내역, 없으면 알림 화면
/// ([notificationId]가 있으면 그 알림에 맞춘다).
class PushTarget {
  const PushTarget({this.history, this.notificationId, this.message});

  final HistoryFocus? history;
  final int? notificationId;

  /// 푸시 본문. 서버가 알림 번호를 주지 않으므로, 알림 목록에서 같은 내용의 알림을 찾는 데 쓴다.
  final String? message;
}

final _pushTaps = StreamController<PushTarget>.broadcast();

/// 알림을 눌러 앱을 연 푸시. 앱이 켜져 있을 때 온 것.
Stream<PushTarget> get pushTaps => _pushTaps.stream;

/// 아직 화면이 받아 가지 못한 푸시 탭. 앱이 꺼져 있다가 열렸거나 로그인 전이면 여기 남는다.
PushTarget? pendingPushTarget;

/// 푸시 데이터에서 가리키는 곳을 읽는다. 문의 번호(`inquiryId`)나 신고 번호
/// (`lossReportId`)가 있으면 내역 화면, 아니면 알림 화면(`notificationId`가 있으면 그 알림)이다.
PushTarget pushTargetOf(Map<String, dynamic> data, {String? message}) {
  final inquiryId = int.tryParse('${data['inquiryId'] ?? ''}');
  if (inquiryId != null) {
    return PushTarget(history: HistoryFocus(report: false, id: inquiryId));
  }
  final reportId = int.tryParse('${data['lossReportId'] ?? ''}');
  if (reportId != null) {
    return PushTarget(history: HistoryFocus(report: true, id: reportId));
  }
  return PushTarget(
    notificationId: int.tryParse(
      '${data['notificationId'] ?? data['alarmId'] ?? ''}',
    ),
    message: message,
  );
}

void _openPush(RemoteMessage message) {
  final target = pushTargetOf(
    message.data,
    message: message.notification?.body,
  );
  pendingPushTarget = target;
  _pushTaps.add(target);
}

/// 푸시 토큰의 출처. 테스트에서는 가짜로 바꿔 끼운다.
abstract interface class PushTokenSource {
  /// 알림 권한을 요청하고 토큰을 돌려준다. 푸시를 쓸 수 없으면 null.
  Future<String?> token();

  Stream<String> get refreshes;
}

/// Firebase Cloud Messaging. 설정 파일(`google-services.json`)이 없으면 아무것도 하지 않는다.
class FirebasePushTokenSource implements PushTokenSource {
  final _refreshes = StreamController<String>.broadcast();
  bool _listening = false;

  @override
  Future<String?> token() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    if (!_listening) {
      _listening = true;
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen(_refreshes.add);
      FirebaseMessaging.onMessageOpenedApp.listen(_openPush);
      final initial = await messaging.getInitialMessage();
      if (initial != null) _openPush(initial);
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        _foregroundPushes.add(
          ForegroundPush(title: notification?.title, body: notification?.body),
        );
      });
    }
    // 서버가 등록 토큰으로 발송(`setToken`)해서 deprecated API를 그대로 쓴다.
    // ignore: deprecated_member_use
    return messaging.getToken();
  }

  @override
  Stream<String> get refreshes => _refreshes.stream;
}

/// 서버 `/alarm/push-tokens` 등록·해제. 푸시가 실패해도 로그인·로그아웃은 계속한다.
class PushRegistrar {
  PushRegistrar({required this._dio, required this._source}) {
    _source.refreshes.listen(_send);
  }

  static const _path = '/alarm/push-tokens';

  final Dio _dio;
  final PushTokenSource _source;
  String? _registered;

  Future<void> register() async {
    try {
      final token = await _source.token();
      if (token != null) await _send(token);
    } catch (e) {
      debugPrint('푸시 토큰 등록 건너뜀: $e');
    }
  }

  /// 로그아웃 전에(인증 토큰이 남아 있을 때) 부른다.
  Future<void> unregister() async {
    try {
      final token =
          _registered ??
          await _source.token().timeout(const Duration(seconds: 5));
      if (token == null) return;
      await _dio.delete(_path, data: {'token': token});
      _registered = null;
    } catch (e) {
      debugPrint('푸시 토큰 해제 실패: $e');
    }
  }

  Future<void> _send(String token) async {
    try {
      await _dio.post(_path, data: {'token': token});
      _registered = token;
    } on DioException catch (e) {
      debugPrint('푸시 토큰 등록 실패: $e');
    }
  }
}
