import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/utils/date_utils.dart';

void main() {
  final now = DateTime(2026, 9, 7, 14, 22);

  test('날짜 묶음 이름: 오늘, 어제, 그 외 날짜', () {
    expect(AppDateUtils.formatDayGroup(now, now: now), '오늘');
    expect(
      AppDateUtils.formatDayGroup(DateTime(2026, 9, 6, 23, 59), now: now),
      '어제',
    );
    expect(
      AppDateUtils.formatDayGroup(DateTime(2026, 9, 1), now: now),
      '2026-09-01',
    );
  });

  test('짧은 시각: 방금, 분, 시간, 어제, 날짜', () {
    String at(Duration ago) =>
        AppDateUtils.formatRelative(now.subtract(ago), now: now);

    expect(at(const Duration(seconds: 30)), '방금');
    expect(at(const Duration(minutes: 10)), '10분 전');
    expect(at(const Duration(hours: 3)), '3시간 전');
    expect(at(const Duration(hours: 20)), '어제');
    expect(at(const Duration(days: 3)), '09-04');
  });

  test('기간: 0인 단위는 빼고, 1분 미만과 지난 기간을 구분한다', () {
    String f(Duration d) => AppDateUtils.formatDuration(d);

    expect(f(const Duration(days: 6, hours: 3, minutes: 5)), '6일 3시간 5분');
    expect(f(const Duration(days: 6, minutes: 5)), '6일 5분');
    expect(f(const Duration(hours: 3)), '3시간');
    expect(f(const Duration(seconds: 30)), '1분 미만');
    expect(f(const Duration(minutes: -1)), '1분 미만');
  });
}
