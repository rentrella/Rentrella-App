import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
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
        notice: '우산을 대여했어요.',
      ),
    );
    on<HomeUmbrellaReturned>(
      (e, emit) => _replace(
        emit,
        () => _umbrellaRepository.returnUmbrella(e.id),
        notice: '우산을 반납했어요.',
      ),
    );
    on<HomeUmbrellaLockChanged>(_onLockChanged);
  }

  final UmbrellaRepository _umbrellaRepository;
  final WeatherRepository _weatherRepository;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    try {
      // 날씨는 외부 서비스라 실패해도 우산 목록은 보여준다.
      WeatherModel? weather;
      try {
        weather = await _weatherRepository.fetchWeather();
      } on ApiException {
        weather = null;
      }
      final umbrellas = await _umbrellaRepository.fetchUmbrellas();
      final availableCount = await _umbrellaRepository.fetchAvailableCount();
      final myRental = await _umbrellaRepository.fetchMyRental();
      emit(
        state.copyWith(
          status: LoadStatus.success,
          weather: weather,
          umbrellas: umbrellas,
          availableCount: availableCount,
          myRental: myRental,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  Future<void> _onLockChanged(
    HomeUmbrellaLockChanged event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(errorMessage: () => null, notice: () => null));
    try {
      final myRental = await _umbrellaRepository.setLocked(
        event.id,
        locked: event.locked,
      );
      emit(
        state.copyWith(
          myRental: myRental,
          notice: () => event.locked ? '우산 잠금을 요청했어요.' : '우산 잠금을 해제했어요.',
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: () => e.message));
    }
  }

  /// 대여/반납 결과로 받은 우산을 목록에서 교체하고 개수·내 대여를 다시 조회
  Future<void> _replace(
    Emitter<HomeState> emit,
    Future<UmbrellaModel> Function() request, {
    required String notice,
  }) async {
    emit(state.copyWith(errorMessage: () => null, notice: () => null));
    try {
      await request();
      // 반납한 칸이 잠겨 있을 수 있어 칸 상태를 서버에서 다시 읽는다.
      final umbrellas = await _umbrellaRepository.fetchUmbrellas();
      final availableCount = await _umbrellaRepository.fetchAvailableCount();
      final myRental = await _umbrellaRepository.fetchMyRental();
      emit(
        state.copyWith(
          umbrellas: umbrellas,
          availableCount: availableCount,
          myRental: myRental,
          notice: () => notice,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: () => e.message));
    }
  }
}
