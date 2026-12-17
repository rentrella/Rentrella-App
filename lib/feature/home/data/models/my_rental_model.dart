import 'package:equatable/equatable.dart';

/// 내 대여 현황 (`GET /umbrella/me` → `{hasRental, deviceId}`)
class MyRentalModel extends Equatable {
  const MyRentalModel({
    required this.hasRental,
    this.deviceId,
    this.rentalId,
    this.locked = true,
  });

  factory MyRentalModel.fromJson(Map<String, dynamic> json) => MyRentalModel(
    hasRental: json['hasRental'] as bool,
    deviceId: (json['deviceId'] as num?)?.toInt(),
    rentalId: (json['rentalId'] as num?)?.toInt(),
  );

  static const none = MyRentalModel(hasRental: false);

  final bool hasRental;

  /// 대여 중인 우산 꽂이(칸) id
  final int? deviceId;

  /// 대여 기록 id. 분실 신고에 쓴다. (서버가 `/umbrella/me`에 내려줘야 한다.)
  final int? rentalId;

  /// 우산이 잠겨 있는지. 잠겨 있으면 "잠금해제", 풀려 있으면 "잠금요청" 버튼을 보여준다.
  // TODO 서버가 잠금 상태를 내려주면 fromJson에서 읽는다.
  final bool locked;

  @override
  List<Object?> get props => [hasRental, deviceId, rentalId, locked];
}
