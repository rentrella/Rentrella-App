part of 'loss_report_bloc.dart';

sealed class LossReportEvent extends Equatable {
  const LossReportEvent();

  @override
  List<Object?> get props => [];
}

final class LossReportCategorySelected extends LossReportEvent {
  const LossReportCategorySelected(this.category);

  final LossReportCategory category;

  @override
  List<Object?> get props => [category];
}

final class LossReportSubmitted extends LossReportEvent {
  const LossReportSubmitted();
}
