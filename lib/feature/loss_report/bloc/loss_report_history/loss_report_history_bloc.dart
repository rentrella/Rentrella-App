import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

part 'loss_report_history_event.dart';
part 'loss_report_history_state.dart';

class LossReportHistoryBloc
    extends Bloc<LossReportHistoryEvent, LossReportHistoryState> {
  LossReportHistoryBloc({required this._lossReportRepository})
    : super(const LossReportHistoryState()) {
    on<LossReportHistoryStarted>(_onStarted);
  }

  final LossReportRepository _lossReportRepository;

  Future<void> _onStarted(
    LossReportHistoryStarted event,
    Emitter<LossReportHistoryState> emit,
  ) async {
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    try {
      final items = await _lossReportRepository.fetchMine();
      emit(state.copyWith(status: LoadStatus.success, items: items));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }
}
