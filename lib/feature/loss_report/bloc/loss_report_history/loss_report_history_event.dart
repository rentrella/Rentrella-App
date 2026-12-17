part of 'loss_report_history_bloc.dart';

sealed class LossReportHistoryEvent extends Equatable {
  const LossReportHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// 처음 열 때, 조회
final class LossReportHistoryStarted extends LossReportHistoryEvent {
  const LossReportHistoryStarted();
}
