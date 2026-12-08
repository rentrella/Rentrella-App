part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// 화면 진입 시 날씨·우산 목록 조회
final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeUmbrellaBorrowed extends HomeEvent {
  const HomeUmbrellaBorrowed(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class HomeUmbrellaReturned extends HomeEvent {
  const HomeUmbrellaReturned(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

/// 대여 중인 우산의 잠금요청([locked] true) · 잠금해제(false)
final class HomeUmbrellaLockChanged extends HomeEvent {
  const HomeUmbrellaLockChanged(this.id, {required this.locked});

  final int id;
  final bool locked;

  @override
  List<Object?> get props => [id, locked];
}
