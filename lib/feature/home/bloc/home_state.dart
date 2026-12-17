part of 'home_bloc.dart';

final class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.weather,
    this.umbrellas = const [],
    this.myRental = MyRentalModel.none,
    this.errorMessage,
    this.notice,
  });

  final LoadStatus status;
  final WeatherModel? weather;
  final List<UmbrellaModel> umbrellas;

  final MyRentalModel myRental;

  /// 조회·대여·반납 실패 메시지 (에러 토스트로 표시)
  final String? errorMessage;

  /// 대여·반납 완료 메시지 (완료 토스트로 표시)
  final String? notice;

  int get total => umbrellas.length;

  /// 나의 상태. 서버가 연체·대여 불가를 알려주면 그대로 따르고,
  /// 없으면 대여 여부와 대여 가능한 우산 수로 짐작한다.
  UmbrellaStatus get myStatus {
    if (myRental.hasRental && myRental.deviceId != null) {
      return myRental.isOverdue
          ? UmbrellaStatus.overdueByMe
          : UmbrellaStatus.rentingByMe;
    }
    if (myRental.status == MyRentalStatus.unavailable) {
      return UmbrellaStatus.unavailable;
    }
    return availableCount > 0
        ? UmbrellaStatus.ready
        : UmbrellaStatus.unavailable;
  }

  /// 대여 가능한 우산 수
  int get availableCount =>
      umbrellas.where((e) => e.status == UmbrellaStatus.ready).length;

  HomeState copyWith({
    LoadStatus? status,
    WeatherModel? weather,
    List<UmbrellaModel>? umbrellas,
    MyRentalModel? myRental,
    ValueGetter<String?>? errorMessage,
    ValueGetter<String?>? notice,
  }) => HomeState(
    status: status ?? this.status,
    weather: weather ?? this.weather,
    umbrellas: umbrellas ?? this.umbrellas,
    myRental: myRental ?? this.myRental,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    notice: notice != null ? notice() : this.notice,
  );

  @override
  List<Object?> get props => [
    status,
    weather,
    umbrellas,
    myRental,
    errorMessage,
    notice,
  ];
}
