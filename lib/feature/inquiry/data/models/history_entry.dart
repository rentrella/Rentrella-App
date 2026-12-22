import 'package:equatable/equatable.dart';
import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';

enum HistoryKind { inquiry, umbrellaLoss, keyLoss }

enum HistoryStatus {
  inProgress('처리 중'),
  done('처리 완료');

  const HistoryStatus(this.label);

  final String label;
}

/// 알림에서 넘어올 때 펼쳐 보여 줄 문의·신고 한 건.
/// 문의와 신고는 번호 체계가 달라 [report]와 함께 써야 구분된다.
class HistoryFocus extends Equatable {
  const HistoryFocus({required this.report, this.id});

  /// 쿼리 값(`type=inquiry|report`, `id`)에서 읽는다. 값이 이상하면 null.
  static HistoryFocus? fromQuery(Map<String, String> query) {
    final type = query['type'];
    if (type != 'inquiry' && type != 'report') return null;
    return HistoryFocus(
      report: type == 'report',
      id: int.tryParse(query['id'] ?? ''),
    );
  }

  final bool report;

  /// 서버가 알림에 문의 번호를 주지 않아(현재 `type`만 있다) 없을 수 있다.
  /// 이때는 [pick]이 가장 최근에 답변·처리된 건을 고른다.
  final int? id;

  Map<String, String> get query => {
    'type': report ? 'report' : 'inquiry',
    if (id != null) 'id': '$id',
  };

  /// [entries] 중 이 포커스가 가리키는 한 건
  HistoryEntry? pick(Iterable<HistoryEntry> entries) {
    final kind = entries.where((e) => e.isInquiry != report);
    if (id != null) {
      return kind.where((e) => e.id == id).firstOrNull;
    }
    final replied = kind.where((e) => e.repliedAt != null).toList()
      ..sort((a, b) => b.repliedAt!.compareTo(a.repliedAt!));
    return replied.firstOrNull;
  }

  @override
  List<Object?> get props => [report, id];
}

/// 문의·신고 내역의 한 줄. 문의와 분실 신고를 같은 모양으로 다룬다.
class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.kind,
    required this.id,
    required this.content,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.reply,
    this.repliedAt,
  });

  factory HistoryEntry.inquiry(InquiryModel model) => HistoryEntry(
    kind: HistoryKind.inquiry,
    id: model.id,
    content: model.content,
    status: model.completed ? HistoryStatus.done : HistoryStatus.inProgress,
    createdAt: model.createdAt,
    completedAt: model.completedAt,
    reply: model.hasAnswer ? model.answer : null,
    repliedAt: model.answeredAt ?? model.completedAt,
  );

  factory HistoryEntry.lossReport(LossReportModel model) {
    final note = model.resolutionNote?.trim() ?? '';
    return HistoryEntry(
      kind: model.isKey ? HistoryKind.keyLoss : HistoryKind.umbrellaLoss,
      id: model.id,
      content: model.description,
      status: switch (model.status) {
        LossReportStatus.open ||
        LossReportStatus.inProgress => HistoryStatus.inProgress,
        LossReportStatus.resolved => HistoryStatus.done,
      },
      createdAt: model.createdAt,
      completedAt: model.resolvedAt,
      reply: note.isEmpty ? null : note,
      repliedAt: model.resolvedAt,
    );
  }

  final HistoryKind kind;

  /// 문의와 신고는 번호 체계가 달라 [kind]와 함께 써야 구분된다.
  final int id;
  final String content;
  final HistoryStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  /// 관리자 답변(문의) 또는 처리 메모(신고)
  final String? reply;
  final DateTime? repliedAt;

  bool get isInquiry => kind == HistoryKind.inquiry;
  bool get done => status == HistoryStatus.done;

  @override
  List<Object?> get props => [
    kind,
    id,
    content,
    status,
    createdAt,
    completedAt,
    reply,
    repliedAt,
  ];
}
