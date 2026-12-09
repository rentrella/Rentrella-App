import 'package:equatable/equatable.dart';

/// 내 정보 (`GET /profile`)
class ProfileModel extends Equatable {
  const ProfileModel({
    required this.name,
    required this.email,
    required this.rentalCount,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    name: json['name'] as String,
    email: json['email'] as String,
    rentalCount: (json['rentalCount'] as num).toInt(),
  );

  final String name;
  final String email;

  /// 지금까지 대여한 횟수
  final int rentalCount;

  @override
  List<Object?> get props => [name, email, rentalCount];
}
