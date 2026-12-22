import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';

void main() {
  test('닫히는 시각까지 남은 초를 센다', () {
    final closesAt = DateTime(2026, 12, 17, 12, 1);
    int? at(int secondsBefore) => ClosingCountdown.secondsLeft(
      closesAt,
      closesAt.subtract(Duration(seconds: secondsBefore)),
    );

    expect(at(60), 60);
    expect(at(15), 15);
    expect(at(0), isNull);
    expect(at(-30), isNull);
    expect(ClosingCountdown.secondsLeft(null, closesAt), isNull);
  });
}
