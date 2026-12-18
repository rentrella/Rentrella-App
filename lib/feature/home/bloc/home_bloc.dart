import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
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
  }) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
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

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    final fetch = ++_latestFetch;
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    try {
      // 날씨는 외부 서비스라 실패해도 우산 목록은 보여준다.
      WeatherModel? weather;
      try {
        weather = await _weatherRepository.fetchWeather();
      } on ApiException {
        weather = null;
      }
      final myRental = await _umbrellaRepository.fetchMyRental();
      final umbrellas = await _umbrellaRepository.fetchUmbrellas(myRental);
      if (fetch != _latestFetch) return;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          weather: weather,
          umbrellas: umbrellas,
          myRental: myRental,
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
