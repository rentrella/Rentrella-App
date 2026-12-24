part of 'inquiry_history_bloc.dart';

sealed class InquiryHistoryEvent extends Equatable {
  const InquiryHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// 처음 열 때(문의·신고를 함께 불러온다), 새 문의를 접수한 뒤 다시 불러올 때
final class InquiryHistoryStarted extends InquiryHistoryEvent {
  const InquiryHistoryStarted();
}
