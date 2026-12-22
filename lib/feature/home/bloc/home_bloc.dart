import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/data/models/weather_model.dart';
import 'package:rentrella/feature/home/data/repositories/umbrella_repository.dart';
import 'package:rentrella/feature/home/data/repositories/weather_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._umbrellaRepository,
    required this._weatherRepository,
    HomeSnapshot? preloaded,
  }) : _skipNextStart = preloaded != null,
       super(
         preloaded == null
             ? const HomeState()
             : HomeState(
                 status: LoadStatus.success,
                 weather: preloaded.weather,
                 myRental: preloaded.myRental,
                 umbrellas: preloaded.umbrellas,
               ),
       ) {
    on<HomeStarted>((event, emit) async {
      try {
        await _onStarted(emit);
      } finally {
        event.done?.complete();
      }
    });
    on<HomePolled>(_onPolled);
    on<HomeUmbrellaBorrowed>(
      (e, emit) => _replace(
        emit,
        () => _umbrellaRepository.borrow(e.id),
        // 방금 반납한 칸을 다시 빌리면 서버가 예약한 잠금을 취소한다.
        onDone: (state) => state.returnedDeviceId == e.id
            ? state.copyWith(
                returnedAt: () => null,
                returnedDeviceId: () => null,
              )
            : state,
        notice: '우산을 대여했어요.',
      ),
    );
    on<HomeUmbrellaReturned>(
      (e, emit) => _replace(
        emit,
        () => _umbrellaRepository.returnUmbrella(e.id),
        onDone: (state) => state.copyWith(
          returnedAt: DateTime.now,
          returnedDeviceId: () => e.id,
        ),
        notice: '우산을 반납했어요.',
      ),
    );
  }

  final UmbrellaRepository _umbrellaRepository;
  final WeatherRepository _weatherRepository;

  /// 가장 최근에 시작한 조회. 늦게 도착한 이전 조회가 덮어쓰지 않게 한다.
  int _latestFetch = 0;

  /// 미리 받은 값으로 시작하면 첫 [HomeStarted]는 다시 조회하지 않는다.
  bool _skipNextStart;

  bool _polling = false;

  Future<void> _onPolled(HomePolled event, Emitter<HomeState> emit) async {
    // 앞선 요청이 늦으면 겹쳐 보내지 않고, 첫 조회 중에는 끼어들지 않는다.
    if (_polling || state.status == LoadStatus.loading) return;
    _polling = true;
    final fetch = _latestFetch;
    try {
      final myRental = await _umbrellaRepository.fetchMyRental();
      final umbrellas = await _umbrellaRepository.fetchUmbrellas(myRental);
      // 그사이 다른 조회나 대여·반납이 있었으면 이전 값이라 버린다.
      if (fetch != _latestFetch) return;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          umbrellas: umbrellas,
          myRental: myRental,
        ),
      );
    } on ApiException {
      // 다음 주기에 다시 받는다.
    } finally {
      _polling = false;
    }
  }

  Future<void> _onStarted(Emitter<HomeState> emit) async {
    if (_skipNextStart) {
      _skipNextStart = false;
      return;
    }
    final fetch = ++_latestFetch;
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    try {
      final data = await fetchHomeSnapshot(
        _umbrellaRepository,
        _weatherRepository,
      );
      if (fetch != _latestFetch) return;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          weather: data.weather,
          umbrellas: data.umbrellas,
          myRental: data.myRental,
        ),
      );
    } on ApiException catch (e) {
      if (fetch != _latestFetch) return;
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// 대여/반납 후 내 대여와 칸 목록을 다시 조회
  Future<void> _replace(
    Emitter<HomeState> emit,
    Future<UmbrellaModel> Function() request, {
    required String notice,
    required HomeState Function(HomeState state) onDone,
  }) async {
    emit(state.copyWith(errorMessage: () => null, notice: () => null));
    try {
      await request();
      // 요청 전에 시작한 조회 결과는 대여·반납 전 상태라 버린다.
      final fetch = ++_latestFetch;
      // 뒤이은 조회가 실패해도 요청은 성공했으니 먼저 반영한다.
      emit(onDone(state));
      // 반납한 칸이 잠겨 있을 수 있어 칸 상태를 서버에서 다시 읽는다.
      final myRental = await _umbrellaRepository.fetchMyRental();
      final umbrellas = await _umbrellaRepository.fetchUmbrellas(myRental);
      if (fetch != _latestFetch) {
        emit(state.copyWith(notice: () => notice));
        return;
      }
      emit(
        state.copyWith(
          status: LoadStatus.success,
          umbrellas: umbrellas,
          myRental: myRental,
          notice: () => notice,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: () => e.message));
    }
  }
}
