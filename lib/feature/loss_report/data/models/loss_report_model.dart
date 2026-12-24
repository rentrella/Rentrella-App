import 'package:equatable/equatable.dart';
import 'package:rentrella/core/network/server_date.dart';

/// 잃어버린 물건 (서버 `category`)
enum LossReportCategory {
  umbrella('UMBRELLA', '우산'),
  key('KEY', '열쇠');

  const LossReportCategory(this.value, this.label);

  final String value;
  final String label;
}

/// 분실 신고 처리 상태
enum LossReportStatus {
  open('OPEN', '접수됨'),
  inProgress('IN_PROGRESS', '처리 중'),
  resolved('RESOLVED', '해결 완료');

  const LossReportStatus(this.value, this.label);

  final String value;
  final String label;

  static LossReportStatus parse(Object? value) =>
      values.firstWhere((e) => e.value == value, orElse: () => open);
}

/// 내가 보낸 분실 신고 (`GET /umbrella/loss-reports/me`)
class LossReportModel extends Equatable {
  const LossReportModel({
    required this.id,
    required this.description,
    required this.status,
    required this.createdAt,
    this.deviceId,
    this.isKey = false,
    this.resolutionNote,
    this.resolvedAt,
  });

  factory LossReportModel.fromJson(Map<String, dynamic> json) =>
      LossReportModel(
        id: (json['id'] as num).toInt(),
        description: json['description'] as String,
        status: LossReportStatus.parse(json['status']),
        createdAt: parseServerDate(json['createdAt'])!,
        deviceId: (json['deviceId'] as num?)?.toInt(),
        isKey: json['category'] == 'KEY',
        resolutionNote: json['resolutionNote'] as String?,
        resolvedAt: parseServerDate(json['resolvedAt']),
      );

  final int id;
  final String description;
  final LossReportStatus status;
  final DateTime createdAt;

  /// 잃어버린 우산의 칸 번호
  final int? deviceId;

  /// 분류가 우산이 아니라 키인지
  final bool isKey;

  /// 관리자가 남긴 처리 메모
  final String? resolutionNote;
  final DateTime? resolvedAt;

  @override
  List<Object?> get props => [
    id,
    description,
    status,
    createdAt,
    deviceId,
    isKey,
    resolutionNote,
    resolvedAt,
  ];
}
