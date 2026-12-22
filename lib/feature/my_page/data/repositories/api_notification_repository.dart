import 'dart:math';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/enum/notification_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/server_date.dart';
import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';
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
    final createdAt = parseServerDate(json['createdAt'])!;
    final rentedAt = parseServerDate(json['rentedAt']);
    final dueAt = parseServerDate(json['dueAt']);
    final returnedAt = parseServerDate(json['returnedAt']);
    final deviceId = (json['deviceId'] as num?)?.toInt();
    final umbrella = deviceId == null
        ? null
        : '우산 #${NumberFormat('00').format(deviceId)}';

    final (status, title) = switch (json['type']) {
      'OVERDUE' => (NotificationStatus.overdue, umbrella ?? '연체 안내'),
      'RETURNED' => (NotificationStatus.returned, umbrella ?? '반납 완료'),
      'INQUIRY_ANSWERED' => (NotificationStatus.inquiry, '문의 답변 도착'),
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
      target: _target(json),
    );
  }

  /// 문의·신고 알림은 대상 번호를 `inquiryId`·`lossReportId`로 알려준다.
  static HistoryFocus? _target(Map<String, dynamic> json) {
    final inquiryId = (json['inquiryId'] as num?)?.toInt();
    if (inquiryId != null) return HistoryFocus(report: false, id: inquiryId);
    final reportId = (json['lossReportId'] as num?)?.toInt();
    if (reportId != null) return HistoryFocus(report: true, id: reportId);
    // 번호가 오기 전에는 문의 알림을 가장 최근 답변으로 안내한다.
    if ('${json['type']}'.startsWith('INQUIRY_')) {
      return const HistoryFocus(report: false);
    }
    return null;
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
