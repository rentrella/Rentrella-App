import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rentrella/core/enum/notification_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';

/// `GET /alarm`, `PATCH /profile/notifications` 연동 구현체
///
/// 서버에 읽음·삭제 API가 없어 읽은 알림과 지운 알림의 id는 기기에 저장한다.
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository({required this._dio, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const pageSize = 5;
  static const _readKey = 'read_alarm_ids';
  static const _deletedKey = 'deleted_alarm_ids';

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<Set<int>> _ids(String key) async => {
    for (final e in (await _storage.read(key: key) ?? '').split(','))
      ?int.tryParse(e),
  };

  Future<void> _saveIds(String key, Set<int> ids) =>
      _storage.write(key: key, value: ids.join(','));

  /// 지우지 않은 알림 전체 (최신순)
  Future<List<NotificationModel>> _fetchAll() async {
    final read = await _ids(_readKey);
    final deleted = await _ids(_deletedKey);

    return guardApi(() async {
      final res = await _dio.get<List<dynamic>>('/alarm');
      return [
        for (final json in res.data!.cast<Map<String, dynamic>>())
          if (!deleted.contains((json['id'] as num).toInt()))
            _toModel(json, read),
      ];
    });
  }

  static NotificationModel _toModel(Map<String, dynamic> json, Set<int> read) {
    final id = (json['id'] as num).toInt();
    final (status, title) = switch (json['type']) {
      'OVERDUE' => (NotificationStatus.overdue, '연체 안내'),
      'INQUIRY_COMPLETED' => (NotificationStatus.inquiry, '문의 처리 완료'),
      _ => (NotificationStatus.service, '서비스 안내'),
    };
    return NotificationModel(
      id: id,
      status: status,
      title: title,
      message: json['message'] as String,
      date: DateTime.parse(json['createdAt'] as String),
      read: read.contains(id),
    );
  }

  @override
  Future<NotificationPage> fetchNotifications({required int page}) async {
    final items = await _fetchAll();
    final lastPage = max(1, (items.length / pageSize).ceil());
    final current = page.clamp(1, lastPage);
    final from = (current - 1) * pageSize;

    return NotificationPage(
      items: items.sublist(from, min(from + pageSize, items.length)),
      page: current,
      lastPage: lastPage,
      total: items.length,
      unread: items.where((e) => !e.read).length,
    );
  }

  @override
  Future<void> readAll() async {
    final items = await _fetchAll();
    await _saveIds(_readKey, {
      ...await _ids(_readKey),
      for (final e in items) e.id,
    });
  }

  @override
  Future<void> deleteRead() async => _saveIds(_deletedKey, {
    ...await _ids(_deletedKey),
    ...await _ids(_readKey),
  });

  @override
  Future<bool> fetchAllowed() => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/profile');
    return res.data!['notificationsEnabled'] as bool;
  });

  @override
  Future<void> updateAllowed(bool allowed) => guardApi(
    () => _dio.patch('/profile/notifications', data: {'enabled': allowed}),
  );
}
