part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// 화면 진입·당겨서 새로고침 때 날씨·우산 목록 조회
final class HomeStarted extends HomeEvent {
  const HomeStarted({this.done});

  /// 조회가 끝나면(실패 포함) 완료한다. 새로고침 표시를 끄는 데 쓴다.
  final Completer<void>? done;
}

/// 주기적으로 내 대여·칸 상태만 조용히 다시 받는다. (로딩 표시·에러 안내 없음)
final class HomePolled extends HomeEvent {
  const HomePolled();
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
