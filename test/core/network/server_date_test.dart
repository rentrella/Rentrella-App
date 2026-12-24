import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/network/server_date.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';

void main() {
  test('시간대 표시가 없으면 UTC로 읽는다', () {
    expect(
      parseServerDate('2026-12-17T22:59:24.200952918'),
      DateTime.utc(2026, 12, 17, 22, 59, 24, 200, 952).toLocal(),
    );
  });

  test('시간대 표시가 있으면 따른다', () {
    final expected = DateTime.utc(2026, 12, 17, 3).toLocal();

    expect(parseServerDate('2026-12-17T03:00:00Z'), expected);
    expect(parseServerDate('2026-12-17T12:00:00+09:00'), expected);
  });

  test('값이 없거나 형식이 틀리면 null', () {
    expect(parseServerDate(null), isNull);
    expect(parseServerDate(''), isNull);
    expect(parseServerDate('어제'), isNull);
  });

  test('서버가 방금 UTC로 보낸 대여는 잠금 카운트다운이 보인다', () {
    final now = DateTime.utc(2026, 12, 17, 3, 0, 10);
    final rental = MyRentalModel.fromJson(const {
      'hasRental': true,
      'closing': true,
      'closesAt': '2026-12-17T03:01:00',
    });

    expect(ClosingCountdown.secondsLeft(rental.closesAt, now.toLocal()), 50);
  });
}
