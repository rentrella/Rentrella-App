import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDurationDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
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
