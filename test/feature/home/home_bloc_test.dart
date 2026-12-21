import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/data/repositories/mock_umbrella_repository.dart';
import 'package:rentrella/feature/home/data/repositories/mock_weather_repository.dart';

void main() {
  HomeBloc build() => HomeBloc(
    umbrellaRepository: MockUmbrellaRepository(),
    weatherRepository: MockWeatherRepository(),
  );

  test('미리 받은 값으로 바로 시작하고, 첫 진입에는 다시 조회하지 않는다', () async {
    final preloader = HomePreloader(
      umbrellaRepository: MockUmbrellaRepository(),
      weatherRepository: MockWeatherRepository(),
    );
    await preloader.load();
    final bloc = HomeBloc(
      umbrellaRepository: MockUmbrellaRepository(),
      weatherRepository: MockWeatherRepository(),
      preloaded: preloader.take(),
    );
    expect(bloc.state.status, LoadStatus.success);
    expect(bloc.state.total, UmbrellaStatus.values.length);
    expect(preloader.take(), isNull);

    final emitted = <HomeState>[];
    final subscription = bloc.stream.listen(emitted.add);
    bloc.add(const HomeStarted());
    await pumpEventQueue();
    expect(emitted, isEmpty);

    bloc.add(const HomeStarted());
    await pumpEventQueue();
    expect(emitted, isNotEmpty);
    await subscription.cancel();
    await bloc.close();
  });

  blocTest<HomeBloc, HomeState>(
    '진입 시 날씨와 우산 목록을 불러온다',
    build: build,
    act: (bloc) => bloc.add(const HomeStarted()),
    verify: (bloc) {
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.weather, isNotNull);
      expect(bloc.state.total, UmbrellaStatus.values.length);
      expect(bloc.state.availableCount, 1);
    },
  );

  blocTest<HomeBloc, HomeState>(
    '대여하면 나의 대여로, 반납하면 대여 가능으로 바뀐다',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted());
      await Future<void>.delayed(Duration.zero);
      final id = bloc.state.umbrellas
          .firstWhere((e) => e.status == UmbrellaStatus.ready)
          .id;

      bloc.add(HomeUmbrellaBorrowed(id));
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.umbrellas.firstWhere((e) => e.id == id).status,
        UmbrellaStatus.rentingByMe,
      );

      bloc.add(HomeUmbrellaReturned(id));
    },
    verify: (bloc) => expect(bloc.state.availableCount, 1),
  );

  test('반납하면 반납 시각과 칸을 기록하고, 그 칸을 다시 빌리면 지운다', () async {
    final bloc = build()..add(const HomeStarted());
    await bloc.stream.firstWhere((s) => s.status == LoadStatus.success);
    final id = bloc.state.myRental.deviceId!;

    bloc.add(HomeUmbrellaReturned(id));
    await bloc.stream.firstWhere((s) => s.notice != null);
    expect(bloc.state.returnedDeviceId, id);
    expect(bloc.state.returnedAt, isNotNull);

    bloc.add(HomeUmbrellaBorrowed(id));
    await bloc.stream.firstWhere((s) => s.returnedAt == null);
    expect(bloc.state.returnedDeviceId, isNull);
    await bloc.close();
  });

  test('주기 조회는 바뀐 칸 상태를 로딩 표시 없이 반영하고, 실패는 알리지 않는다', () async {
    final repository = _SlowUmbrellaRepository();
    final bloc = HomeBloc(
      umbrellaRepository: repository,
      weatherRepository: MockWeatherRepository(),
    )..add(const HomeStarted());
    await bloc.stream.firstWhere((s) => s.status == LoadStatus.success);
    final id = bloc.state.myRental.deviceId!;

    // 다른 곳에서 반납된 상황
    await repository.returnUmbrella(id);
    final emitted = <HomeState>[];
    final subscription = bloc.stream.listen(emitted.add);
    bloc.add(const HomePolled());
    await pumpEventQueue();
    expect(emitted.single.status, LoadStatus.success);
    expect(emitted.single.myRental.deviceId, isNot(id));

    repository.fail = true;
    bloc.add(const HomePolled());
    await pumpEventQueue();
    expect(emitted, hasLength(1));

    await subscription.cancel();
    await bloc.close();
  });

  test('늦게 도착한 이전 조회는 반납 뒤의 상태를 덮어쓰지 않는다', () async {
    final repository = _SlowUmbrellaRepository();
    final bloc = HomeBloc(
      umbrellaRepository: repository,
      weatherRepository: MockWeatherRepository(),
    )..add(const HomeStarted());
    await bloc.stream.firstWhere((s) => s.status == LoadStatus.success);
    final id = bloc.state.myRental.deviceId!;

    // 두 번째 조회는 반납 전 목록을 받아 둔 채 응답을 늦춘다.
    final gate = repository.gate = Completer<void>();
    bloc.add(const HomeStarted());
    await pumpEventQueue();
    bloc.add(HomeUmbrellaReturned(id));
    await bloc.stream.firstWhere((s) => s.notice != null);
    final returned = bloc.state;

    gate.complete();
    await pumpEventQueue();

    expect(bloc.state, returned);
    await bloc.close();
  });
}

/// [gate]를 걸면 다음 목록 조회 하나가 그때까지 응답하지 않는다.
class _SlowUmbrellaRepository extends MockUmbrellaRepository {
  Completer<void>? gate;
  bool fail = false;

  @override
  Future<List<UmbrellaModel>> fetchUmbrellas(MyRentalModel myRental) async {
    if (fail) throw const ApiException('실패');
    final waiting = gate;
    gate = null;
    final result = List.of(await super.fetchUmbrellas(myRental));
    await waiting?.future;
    return result;
  }
}
