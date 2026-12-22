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

  /// 칸이 자동으로 닫히는 예정 시각. 서버가 알려주면 그 값을 쓴다.
  /// 서버가 아직 닫기 명령을 만들기 전(기기가 대여·반납을 처리하는 동안)에는
  /// 앱이 기록한 시각에 [AppPolicy.autoLockDelay]를 더해 짐작한다.
  DateTime? closesAtOf(UmbrellaModel item) {
    if (myRental.hasRental && item.id == myRental.deviceId) {
      return myRental.closesAt ??
          myRental.rentedAt?.add(AppPolicy.autoLockDelay);
    }
    if (item.closesAt != null) return item.closesAt;
    if (item.id == returnedDeviceId) {
      return returnedAt?.add(AppPolicy.autoLockDelay);
    }
    return null;
  }

  /// 방금 반납한 칸이 닫히는 예정 시각
  DateTime? get returnClosesAt {
    for (final item in umbrellas) {
      if (item.id == returnedDeviceId) return closesAtOf(item);
    }
    return returnedAt?.add(AppPolicy.autoLockDelay);
  }

  /// 내가 대여 중인 칸이 닫히는 예정 시각
  DateTime? get myClosesAt =>
      myRental.closesAt ?? myRental.rentedAt?.add(AppPolicy.autoLockDelay);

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
