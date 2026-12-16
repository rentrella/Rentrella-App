import 'package:equatable/equatable.dart';

/// 서버가 알려주는 나의 대여 상태
enum MyRentalStatus {
  available('AVAILABLE'),
  renting('RENTING'),
  overdue('OVERDUE'),
  unavailable('UNAVAILABLE');

  const MyRentalStatus(this.value);

  final String value;

  static MyRentalStatus? parse(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }
}

/// 내 대여 현황 (`GET /umbrella/me`)
class MyRentalModel extends Equatable {
  const MyRentalModel({
    required this.hasRental,
    this.deviceId,
    this.rentalId,
    this.status,
    this.rentedAt,
    this.dueAt,
    this.locked = true,
    this.lockAvailableAt,
    this.unavailableReason,
    this.totalCount,
    this.availableCount,
  });

  factory MyRentalModel.fromJson(Map<String, dynamic> json) => MyRentalModel(
    hasRental: json['hasRental'] as bool,
    deviceId: (json['deviceId'] as num?)?.toInt(),
    rentalId: (json['rentalId'] as num?)?.toInt(),
    status: MyRentalStatus.parse(json['status']),
    rentedAt: _date(json['rentedAt']),
    dueAt: _date(json['dueAt']),
    lockAvailableAt: _date(json['lockAvailableAt']),
    unavailableReason: json['unavailableReason'] as String?,
    totalCount: (json['totalCount'] as num?)?.toInt(),
    availableCount: (json['availableCount'] as num?)?.toInt(),
  );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static const none = MyRentalModel(hasRental: false);

  final bool hasRental;

  /// 대여 중인 우산 꽂이(칸) id
  final int? deviceId;

  /// 대여 기록 id. 분실 신고에 쓴다. (서버가 아직 내려주지 않는다.)
  final int? rentalId;

  /// 서버가 알려주는 나의 상태. 없으면 [hasRental]로 짐작한다.
  final MyRentalStatus? status;

  /// 대여 시작 시각
  final DateTime? rentedAt;

  /// 반납 기한
  final DateTime? dueAt;

  /// 우산이 잠겨 있는지. 잠겨 있으면 "잠금해제", 풀려 있으면 "잠금요청" 버튼을 보여준다.
  /// 서버에는 우산 잠금 값이 없다. 응답의 `locked`는 계정의 대여 정지 여부라 읽지 않는다.
  final bool locked;

  /// 다음 잠금 변경이 가능해지는 시각 (쿨다운)
  final DateTime? lockAvailableAt;

  /// 대여할 수 없는 사유 (대여 불가일 때)
  final String? unavailableReason;

  /// 전체 우산 수, 대여 가능한 우산 수
  final int? totalCount;
  final int? availableCount;

  bool get isOverdue => status == MyRentalStatus.overdue;

  @override
  List<Object?> get props => [
    hasRental,
    deviceId,
    rentalId,
    status,
    rentedAt,
    dueAt,
    locked,
    lockAvailableAt,
    unavailableReason,
    totalCount,
    availableCount,
  ];
}
