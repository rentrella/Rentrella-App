part of 'home_bloc.dart';

final class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.weather,
    this.umbrellas = const [],
    this.myRental = MyRentalModel.none,
    this.returnedAt,
    this.returnedDeviceId,
    this.errorMessage,
    this.notice,
  });

  final LoadStatus status;
  final WeatherModel? weather;
  final List<UmbrellaModel> umbrellas;

  final MyRentalModel myRental;

  /// 방금 반납한 시각과 칸. 서버는 반납 시각을 주지 않아 앱이 기록한다. (자동 잠금 카운트다운용)
  final DateTime? returnedAt;
  final int? returnedDeviceId;

  /// 조회·대여·반납 실패 메시지 (에러 토스트로 표시)
  final String? errorMessage;

  /// 대여·반납 완료 메시지 (완료 토스트로 표시)
  final String? notice;

  int get total => umbrellas.length;

  /// 칸의 닫힘 정보. 서버가 알려준 값을 쓰고, 방금 대여·반납을 요청했다면
  /// 서버가 닫는 시각을 줄 때까지 [ClosingPhase.opening]으로 기다린다.
  ClosingInfo closingOf(UmbrellaModel item) {
    if (myRental.hasRental && item.id == myRental.deviceId) return myClosing;
    final returned = item.id == returnedDeviceId ? returnedAt : null;
    return ClosingInfo(
      closesAt: item.closesAt,
      closing: item.closing,
      openingUntil: returned?.add(AppPolicy.openingTimeout),
    );
  }

  /// 방금 반납한 칸의 닫힘 정보
  ClosingInfo? get returnClosing {
    for (final item in umbrellas) {
      if (item.id == returnedDeviceId) return closingOf(item);
    }
    return null;
  }

  /// 내가 대여 중인 칸의 닫힘 정보
  ClosingInfo get myClosing => ClosingInfo(
    closesAt: myRental.closesAt,
    closing: myRental.closing,
    openingUntil: myRental.rentedAt?.add(AppPolicy.openingTimeout),
  );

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
    ValueGetter<DateTime?>? returnedAt,
    ValueGetter<int?>? returnedDeviceId,
    ValueGetter<String?>? errorMessage,
    ValueGetter<String?>? notice,
  }) => HomeState(
    status: status ?? this.status,
    weather: weather ?? this.weather,
    umbrellas: umbrellas ?? this.umbrellas,
    myRental: myRental ?? this.myRental,
    returnedAt: returnedAt != null ? returnedAt() : this.returnedAt,
    returnedDeviceId: returnedDeviceId != null
        ? returnedDeviceId()
        : this.returnedDeviceId,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    notice: notice != null ? notice() : this.notice,
  );

  @override
  List<Object?> get props => [
    status,
    weather,
    umbrellas,
    myRental,
    returnedAt,
    returnedDeviceId,
    errorMessage,
    notice,
  ];
}
