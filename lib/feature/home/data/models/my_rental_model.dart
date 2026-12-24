import 'package:equatable/equatable.dart';
import 'package:rentrella/core/network/server_date.dart';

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
    this.unavailableReason,
    this.totalCount,
    this.availableCount,
    this.closing = false,
    this.closesAt,
  });

  factory MyRentalModel.fromJson(Map<String, dynamic> json) => MyRentalModel(
    hasRental: json['hasRental'] as bool,
    deviceId: (json['deviceId'] as num?)?.toInt(),
    rentalId: (json['rentalId'] as num?)?.toInt(),
    status: MyRentalStatus.parse(json['status']),
    rentedAt: parseServerDate(json['rentedAt']),
    dueAt: parseServerDate(json['dueAt']),
    unavailableReason: json['unavailableReason'] as String?,
    totalCount: (json['totalCount'] as num?)?.toInt(),
    availableCount: (json['availableCount'] as num?)?.toInt(),
    closing: json['closing'] == true,
    closesAt: json['closing'] == true
        ? parseServerDate(json['closesAt'])
        : null,
  );

  static const none = MyRentalModel(hasRental: false);

  final bool hasRental;

  /// 대여 중인 우산 꽂이(칸) id
  final int? deviceId;

  /// 대여 기록 id. 분실 신고에 쓴다.
  final int? rentalId;

  /// 서버가 알려주는 나의 상태. 없으면 [hasRental]로 짐작한다.
  final MyRentalStatus? status;

  /// 대여 시작 시각
  final DateTime? rentedAt;

  /// 반납 기한
  final DateTime? dueAt;

  /// 대여할 수 없는 사유 (대여 불가일 때)
  final String? unavailableReason;

  /// 전체 우산 수, 대여 가능한 우산 수
  final int? totalCount;
  final int? availableCount;

  /// 대여한 칸이 자동으로 닫히는 중인지 (닫기 명령이 대기 중인지)
  final bool closing;

  /// 대여한 칸을 닫는 시각. 닫히는 중이 아니면 null
  final DateTime? closesAt;

  bool get isOverdue => status == MyRentalStatus.overdue;

  @override
  List<Object?> get props => [
    hasRental,
    deviceId,
    rentalId,
    status,
    rentedAt,
    dueAt,
    unavailableReason,
    totalCount,
    availableCount,
    closing,
    closesAt,
  ];
}
