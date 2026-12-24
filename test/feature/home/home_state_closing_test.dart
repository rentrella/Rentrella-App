import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';

void main() {
  test('/me는 closing이 true일 때만 closesAt을 읽는다', () {
    final closing = MyRentalModel.fromJson(const {
      'hasRental': true,
      'closing': true,
      'closesAt': '2026-12-22T03:01:00Z',
    });
    final open = MyRentalModel.fromJson(const {
      'hasRental': true,
      'closing': false,
      'closesAt': '2026-12-22T03:01:00Z',
    });

    expect(closing.closesAt, DateTime.utc(2026, 12, 22, 3, 1).toLocal());
    expect(open.closesAt, isNull);
  });

  test('서버가 알려준 닫힘 시각을 쓰고, 방금 반납한 칸은 닫는 시각이 올 때까지 여는 중으로 본다', () {
    final server = DateTime.utc(2026, 12, 22, 3, 1);
    final returnedAt = DateTime.now();
    final state = HomeState(
      umbrellas: [
        UmbrellaModel(
          id: 1,
          status: UmbrellaStatus.ready,
          closing: true,
          closesAt: server,
        ),
        const UmbrellaModel(id: 2, status: UmbrellaStatus.ready),
        const UmbrellaModel(id: 3, status: UmbrellaStatus.ready),
      ],
      returnedAt: returnedAt,
      returnedDeviceId: 2,
    );

    expect(state.closingOf(state.umbrellas[0]).closesAt, server);
    expect(
      state.closingOf(state.umbrellas[1]).phaseAt(DateTime.now()),
      ClosingPhase.opening,
    );
    expect(
      state.closingOf(state.umbrellas[2]).phaseAt(DateTime.now()),
      ClosingPhase.idle,
    );
    expect(state.returnClosing, state.closingOf(state.umbrellas[1]));
  });
}
