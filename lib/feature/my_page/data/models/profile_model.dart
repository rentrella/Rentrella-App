import 'package:equatable/equatable.dart';
import 'package:rentrella/core/network/server_date.dart';

/// 내 정보 (`GET /profile`)
class ProfileModel extends Equatable {
  const ProfileModel({
    required this.name,
    required this.email,
    this.grade,
    this.classNumber,
    this.number,
    this.joinedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    name: json['name'] as String,
    email: json['email'] as String,
    grade: (json['grade'] as num?)?.toInt(),
    classNumber: (json['classNumber'] as num?)?.toInt(),
    number: (json['number'] as num?)?.toInt(),
    joinedAt: parseServerDate(json['registeredAt']),
  );

  final String name;
  final String email;
  final int? grade;
  final int? classNumber;
  final int? number;
  final DateTime? joinedAt;

  /// "2학년 1반 05번". 하나라도 없으면 null
  String? get studentLabel =>
      grade == null || classNumber == null || number == null
      ? null
      : '$grade학년 $classNumber반 ${'$number'.padLeft(2, '0')}번';

  @override
  List<Object?> get props => [
    name,
    email,
    grade,
    classNumber,
    number,
    joinedAt,
  ];
}
