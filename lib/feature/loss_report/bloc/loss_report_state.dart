part of 'loss_report_bloc.dart';

final class LossReportState extends Equatable {
  const LossReportState({
    this.description = '',
    this.status = FormStatus.initial,
    this.errorMessage,
  });

  final String description;
  final FormStatus status;

  /// 접수 실패 메시지 (토스트로 표시)
  final String? errorMessage;

  /// 분실 경위를 입력해야 신고 버튼이 켜진다.
  bool get canSubmit => !status.isSubmitting && description.trim().isNotEmpty;

  LossReportState copyWith({
    String? description,
    FormStatus? status,
    ValueGetter<String?>? errorMessage,
  }) => LossReportState(
    description: description ?? this.description,
    status: status ?? this.status,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [description, status, errorMessage];
}
