part of 'loss_report_history_bloc.dart';

final class LossReportHistoryState extends Equatable {
  const LossReportHistoryState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<LossReportModel> items;

  /// 조회 실패 메시지 (에러 토스트로 표시)
  final String? errorMessage;

  LossReportHistoryState copyWith({
    LoadStatus? status,
    List<LossReportModel>? items,
    ValueGetter<String?>? errorMessage,
  }) => LossReportHistoryState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [status, items, errorMessage];
}
