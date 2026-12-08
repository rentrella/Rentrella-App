part of 'inquiry_bloc.dart';

final class InquiryState extends Equatable {
  const InquiryState({
    this.type = InquiryType.rental,
    this.content = '',
    this.status = FormStatus.initial,
    this.errorMessage,
  });

  final InquiryType type;
  final String content;
  final FormStatus status;

  /// 접수 실패 메시지 (스낵바로 표시)
  final String? errorMessage;

  /// 내용을 입력해야 제출 버튼이 켜진다.
  bool get canSubmit => !status.isSubmitting && content.trim().isNotEmpty;

  InquiryState copyWith({
    InquiryType? type,
    String? content,
    FormStatus? status,
    ValueGetter<String?>? errorMessage,
  }) => InquiryState(
    type: type ?? this.type,
    content: content ?? this.content,
    status: status ?? this.status,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [type, content, status, errorMessage];
}
