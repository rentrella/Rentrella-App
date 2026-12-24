part of 'loss_report_bloc.dart';

final class LossReportState extends Equatable {
  const LossReportState({
    this.category = LossReportCategory.umbrella,
    this.status = FormStatus.initial,
    this.errorMessage,
  });

  final LossReportCategory category;
  final FormStatus status;

  /// 접수 실패 메시지 (토스트로 표시)
  final String? errorMessage;

  bool get canSubmit => !status.isSubmitting;

  LossReportState copyWith({
    LossReportCategory? category,
    FormStatus? status,
    ValueGetter<String?>? errorMessage,
  }) => LossReportState(
    category: category ?? this.category,
    status: status ?? this.status,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [category, status, errorMessage];
}
