part of 'inquiry_history_bloc.dart';

final class InquiryHistoryState extends Equatable {
  const InquiryHistoryState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<InquiryModel> items;

  /// 조회 실패 메시지 (에러 토스트로 표시)
  final String? errorMessage;

  int get pendingCount => items.where((e) => !e.completed).length;
  int get completedCount => items.where((e) => e.completed).length;

  InquiryHistoryState copyWith({
    LoadStatus? status,
    List<InquiryModel>? items,
    ValueGetter<String?>? errorMessage,
  }) => InquiryHistoryState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [status, items, errorMessage];
}
