import 'package:equatable/equatable.dart';
import 'package:rentrella/core/network/server_date.dart';

/// 내가 남긴 문의 (`GET /inquiry/me`)
class InquiryModel extends Equatable {
  const InquiryModel({
    required this.id,
    required this.content,
    required this.createdAt,
    this.completedAt,
    this.answer,
    this.answeredAt,
  });

  factory InquiryModel.fromJson(Map<String, dynamic> json) => InquiryModel(
    id: (json['id'] as num).toInt(),
    content: json['content'] as String,
    createdAt: parseServerDate(json['createdAt'])!,
    completedAt: parseServerDate(json['completedAt']),
    answer: json['answer'] as String?,
    answeredAt: parseServerDate(json['answeredAt']),
  );

  final int id;
  final String content;
  final DateTime createdAt;

  /// 관리자가 처리 완료한 시각. 없으면 처리 중이다.
  final DateTime? completedAt;

  /// 관리자 답변. 처리 완료여도 답변이 없을 수 있다.
  final String? answer;
  final DateTime? answeredAt;

  bool get completed => completedAt != null;
  bool get hasAnswer => answer != null && answer!.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    content,
    createdAt,
    completedAt,
    answer,
    answeredAt,
  ];
}
