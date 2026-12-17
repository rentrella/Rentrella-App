import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

part 'inquiry_history_event.dart';
part 'inquiry_history_state.dart';

class InquiryHistoryBloc
    extends Bloc<InquiryHistoryEvent, InquiryHistoryState> {
  InquiryHistoryBloc({required this._inquiryRepository})
    : super(const InquiryHistoryState()) {
    on<InquiryHistoryStarted>(_onStarted);
  }

  final InquiryRepository _inquiryRepository;

  Future<void> _onStarted(
    InquiryHistoryStarted event,
    Emitter<InquiryHistoryState> emit,
  ) async {
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    try {
      final items = await _inquiryRepository.fetchMine();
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
