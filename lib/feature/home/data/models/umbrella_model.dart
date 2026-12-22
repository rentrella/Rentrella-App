import 'package:equatable/equatable.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';

class UmbrellaModel extends Equatable {
  const UmbrellaModel({
    required this.id,
    required this.status,
    this.user,
    this.message,
    this.closing = false,
    this.closesAt,
  });

  final int id;
  final UmbrellaStatus status;

  /// 대여 중인 사용자 이름 (다른 유저가 대여·연체 중일 때)
  final String? user;

  /// 서버가 알려주는 칸 안내 문구 (잠긴 칸의 사유)
  final String? message;

  /// 칸이 자동으로 닫히는 중인지 (닫기 명령이 대기 중인지)
  final bool closing;

  /// 칸을 닫는 시각. 닫히는 중이 아니면 null
  final DateTime? closesAt;

  UmbrellaModel copyWith({UmbrellaStatus? status, String? user}) =>
      UmbrellaModel(
        id: id,
        status: status ?? this.status,
        user: user ?? this.user,
        message: message,
        closing: closing,
        closesAt: closesAt,
      );

  @override
  List<Object?> get props => [id, status, user, message, closing, closesAt];
}
