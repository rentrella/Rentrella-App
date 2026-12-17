import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';

void main() {
  test('대여 후 60초 동안만 남은 초를 센다', () {
    final rentedAt = DateTime(2026, 12, 17, 12);
    int? at(int seconds) => ClosingCountdown.secondsLeft(
      rentedAt,
      rentedAt.add(Duration(seconds: seconds)),
    );

    expect(at(0), 60);
    expect(at(45), 15);
    expect(at(60), isNull);
    expect(at(-30), 60);
    expect(ClosingCountdown.secondsLeft(null, rentedAt), isNull);
  });
}
