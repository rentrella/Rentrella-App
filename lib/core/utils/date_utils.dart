import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDurationDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  /// 기간을 "6일 3시간 5분"처럼 읽기 쉽게. 0인 단위는 빼고, 1분이 안 되면 '1분 미만'.
  /// 연체 표시의 앞 "+"는 쓰는 쪽에서 붙인다.
  static String formatDuration(Duration duration) {
    if (duration.inMinutes < 1) return '1분 미만';
    final parts = [
      if (duration.inDays > 0) '${duration.inDays}일',
      if (duration.inHours % 24 > 0) '${duration.inHours % 24}시간',
      if (duration.inMinutes % 60 > 0) '${duration.inMinutes % 60}분',
    ];
    return parts.join(' ');
  }

  /// 알림 목록의 날짜 묶음 이름 — 오늘, 어제, 그 외에는 yyyy-MM-dd
  static String formatDayGroup(DateTime date, {DateTime? now}) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final days = today.difference(DateUtils.dateOnly(date)).inDays;
    return switch (days) {
      0 => '오늘',
      1 => '어제',
      _ => DateFormat('yyyy-MM-dd').format(date),
    };
  }

  /// 알림 카드의 짧은 시각 — 방금, n분 전, n시간 전, 어제, MM-dd
  static String formatRelative(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(date);
    if (diff.isNegative) return DateFormat('MM-dd').format(date);
    if (diff.inMinutes < 1) return '방금';
    if (diff.inHours < 1) return '${diff.inMinutes}분 전';

    final days = DateUtils.dateOnly(
      current,
    ).difference(DateUtils.dateOnly(date)).inDays;
    return switch (days) {
      0 => '${diff.inHours}시간 전',
      1 => '어제',
      _ => DateFormat('MM-dd').format(date),
    };
  }
}
