import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';

void main() {
  final now = DateTime(2026, 12, 17, 12);

  test('닫는 시각까지 남은 초를 센다', () {
    final closesAt = now.add(const Duration(seconds: 60));
    int? at(int secondsBefore) => ClosingCountdown.secondsLeft(
      closesAt,
      closesAt.subtract(Duration(seconds: secondsBefore)),
    );

    expect(at(60), 60);
    expect(at(15), 15);
    expect(at(0), isNull);
    expect(at(-30), isNull);
    expect(ClosingCountdown.secondsLeft(null, now), isNull);
  });

  group('단계', () {
    test('닫는 시각을 받으면 카운트하고, 지나면 서버가 닫는 중이라 할 때만 닫는 중', () {
      final closesAt = now.add(const Duration(seconds: 10));
      final closing = ClosingInfo(closesAt: closesAt, closing: true);

      expect(closing.phaseAt(now), ClosingPhase.counting);
      expect(
        closing.phaseAt(now.add(const Duration(seconds: 10))),
        ClosingPhase.closing,
      );
      expect(
        ClosingInfo(
          closesAt: closesAt,
        ).phaseAt(now.add(const Duration(seconds: 10))),
        ClosingPhase.idle,
      );
    });

    test('요청 직후 닫는 시각이 오기 전에는 한도까지 여는 중', () {
      final info = ClosingInfo(
        openingUntil: now.add(const Duration(seconds: 30)),
      );

      expect(info.phaseAt(now), ClosingPhase.opening);
      expect(
        info.phaseAt(now.add(const Duration(seconds: 30))),
        ClosingPhase.idle,
      );
    });

    test('서버가 닫는 시각을 주면 여는 중이 끝난다', () {
      final info = ClosingInfo(
        closesAt: now.add(const Duration(seconds: 60)),
        closing: true,
        openingUntil: now.add(const Duration(seconds: 30)),
      );

      expect(info.phaseAt(now), ClosingPhase.counting);
    });
  });
}
