import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

part 'loss_report_event.dart';
part 'loss_report_state.dart';

class LossReportBloc extends Bloc<LossReportEvent, LossReportState> {
  LossReportBloc({required this._lossReportRepository, required this._rentalId})
    : super(const LossReportState()) {
    on<LossReportCategorySelected>(
      (e, emit) => emit(state.copyWith(category: e.category)),
    );
    on<LossReportSubmitted>(_onSubmitted);
  }

  final LossReportRepository _lossReportRepository;

  /// 신고할 대여 id (`/umbrella/me`)
  final int _rentalId;

  Future<void> _onSubmitted(
    LossReportSubmitted event,
    Emitter<LossReportState> emit,
  ) async {
    if (!state.canSubmit) return;

    emit(
      state.copyWith(status: FormStatus.submitting, errorMessage: () => null),
    );
    try {
      await _lossReportRepository.submit(
        rentalId: _rentalId,
        category: state.category,
      );
      emit(state.copyWith(status: FormStatus.success));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: FormStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }
}
