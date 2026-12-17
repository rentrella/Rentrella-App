import 'dart:math';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/enum/notification_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';

/// `GET /alarm`, `PATCH /alarm/{id}/read`, `PATCH·DELETE /alarm/read`, `PATCH /profile/notifications` 연동 구현체
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository({required this._dio});

  static const pageSize = 5;

  final Dio _dio;

  /// 알림 전체 (서버가 최신순으로 준다)
  Future<List<NotificationModel>> _fetchAll() => guardApi(() async {
    final res = await _dio.get<List<dynamic>>('/alarm');
    return [
      for (final json in res.data!.cast<Map<String, dynamic>>()) _toModel(json),
    ];
  });

  /// 연체·반납 알림은 `deviceId`, `rentedAt`, `dueAt`, `returnedAt`도 함께 온다.
  static NotificationModel _toModel(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(json['createdAt'] as String);
    final rentedAt = DateTime.tryParse(json['rentedAt'] as String? ?? '');
    final dueAt = DateTime.tryParse(json['dueAt'] as String? ?? '');
    final returnedAt = DateTime.tryParse(json['returnedAt'] as String? ?? '');
    final deviceId = (json['deviceId'] as num?)?.toInt();
    final umbrella = deviceId == null
        ? null
        : '우산 #${NumberFormat('00').format(deviceId)}';

    final (status, title) = switch (json['type']) {
      'OVERDUE' => (NotificationStatus.overdue, umbrella ?? '연체 안내'),
      'RETURNED' => (NotificationStatus.returned, umbrella ?? '반납 완료'),
      'INQUIRY_COMPLETED' => (NotificationStatus.inquiry, '문의 처리 완료'),
      _ => (NotificationStatus.service, '서비스 안내'),
    };
    final overdue = status == NotificationStatus.overdue && dueAt != null
        ? DateTime.now().difference(dueAt)
        : null;

    return NotificationModel(
      id: (json['id'] as num).toInt(),
      status: status,
      title: title,
      message: json['message'] as String,
      date: rentedAt ?? createdAt,
      endDate: status == NotificationStatus.returned ? returnedAt : dueAt,
      overdue: overdue == null || overdue.isNegative ? null : overdue,
      read: json['read'] as bool? ?? false,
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
  Future<void> read(int id) => guardApi(() => _dio.patch('/alarm/$id/read'));

  @override
  Future<void> readAll() => guardApi(() => _dio.patch('/alarm/read'));

  @override
  Future<void> deleteRead() => guardApi(() => _dio.delete('/alarm/read'));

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
