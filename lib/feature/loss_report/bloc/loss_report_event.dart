part of 'loss_report_bloc.dart';

sealed class LossReportEvent extends Equatable {
  const LossReportEvent();

  @override
  List<Object?> get props => [];
}

final class LossReportDescriptionChanged extends LossReportEvent {
  const LossReportDescriptionChanged(this.description);

  final String description;

  @override
  List<Object?> get props => [description];
}

final class LossReportSubmitted extends LossReportEvent {
  const LossReportSubmitted();
}
