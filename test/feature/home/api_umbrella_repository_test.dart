import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_client.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/repositories/api_umbrella_repository.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  const accepted = {'status': 'success', 'msg': '명령 접수됨'};

  late FakeHttpAdapter adapter;
  late ApiUmbrellaRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter();
    repository = ApiUmbrellaRepository(
      dio: createApiClient(
        tokenStorage: MemoryTokenStorage(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
        baseUrl: 'http://test',
        adapter: adapter,
      ),
    );
  });

  test('GET /umbrella/me → 내 대여', () async {
    adapter.on('GET /umbrella/me', 200, {'hasRental': true, 'deviceId': 3});

    expect(
      await repository.fetchMyRental(),
      const MyRentalModel(hasRental: true, deviceId: 3),
    );
  });

  test('GET /umbrella/me → 대여 없음', () async {
    adapter.on('GET /umbrella/me', 200, {'hasRental': false, 'deviceId': null});

    expect(await repository.fetchMyRental(), MyRentalModel.none);
  });

  test('우산 목록: 칸 상태에 내 대여를 겹쳐 보여준다', () async {
    adapter.on('GET /umbrella/slots', 200, [
      {'deviceId': 1, 'status': 'AVAILABLE'},
      {'deviceId': 2, 'status': 'RENTED'},
      {'deviceId': 3, 'status': 'RENTED'},
      {'deviceId': 4, 'status': 'LOCKED'},
    ]);

    final list = await repository.fetchUmbrellas(
      const MyRentalModel(hasRental: true, deviceId: 2),
    );

    expect(list.map((e) => e.status), [
      UmbrellaStatus.ready,
      UmbrellaStatus.rentingByMe,
      UmbrellaStatus.rented,
      UmbrellaStatus.unavailable,
    ]);
  });

  test('우산 목록: 연체와 잠긴 사유를 반영한다', () async {
    adapter.on('GET /umbrella/slots', 200, [
      {'deviceId': 1, 'status': 'RENTED', 'rentalStatus': 'OVERDUE'},
      {
        'deviceId': 2,
        'status': 'LOCKED',
        'lockReason': 'BROKEN',
        'message': '고장으로 사용할 수 없어요',
      },
      {
        'deviceId': 3,
        'status': 'LOCKED',
        'lockReason': 'MAINTENANCE',
        'message': '점검 중이라 사용할 수 없어요',
      },
    ]);

    final list = await repository.fetchUmbrellas(MyRentalModel.none);

    expect(list.map((e) => e.status), [
      UmbrellaStatus.overdue,
      UmbrellaStatus.broken,
      UmbrellaStatus.unavailable,
    ]);
    expect(list[1].message, '고장으로 사용할 수 없어요');
  });

  test('대여: POST /umbrella/Rental {deviceId}', () async {
    adapter.on('POST /umbrella/Rental', 200, accepted);

    final result = await repository.borrow(2);

    final req = adapter.requests.single;
    expect(adapter.bodyOf(req), {'deviceId': 2});
    expect(req.headers['Authorization'], 'Bearer access');
    expect(result.status, UmbrellaStatus.rentingByMe);
  });

  test('반납: POST /umbrella/return {deviceId}', () async {
    adapter.on('POST /umbrella/return', 200, accepted);

    final result = await repository.returnUmbrella(2);

    expect(adapter.bodyOf(adapter.requests.single), {'deviceId': 2});
    expect(result.status, UmbrellaStatus.ready);
  });

  test('status가 success가 아니면 msg로 실패한다', () async {
    adapter.on('POST /umbrella/Rental', 200, {
      'status': 'fail',
      'msg': '대여할 수 없는 상태입니다.',
    });

    await expectLater(
      repository.borrow(2),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          '대여할 수 없는 상태입니다.',
        ),
      ),
    );
  });
}
