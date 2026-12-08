import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';
import 'package:rentrella/feature/inquiry/inquiry_type.dart';

part 'inquiry_event.dart';
part 'inquiry_state.dart';

class InquiryBloc extends Bloc<InquiryEvent, InquiryState> {
  InquiryBloc({required this._inquiryRepository})
    : super(const InquiryState()) {
    on<InquiryTypeChanged>((e, emit) => emit(state.copyWith(type: e.type)));
    on<InquiryContentChanged>(
      (e, emit) => emit(state.copyWith(content: e.content)),
    );
    on<InquirySubmitted>(_onSubmitted);
  }

  final InquiryRepository _inquiryRepository;

  Future<void> _onSubmitted(
    InquirySubmitted event,
    Emitter<InquiryState> emit,
  ) async {
    if (!state.canSubmit) return;

    emit(
      state.copyWith(status: FormStatus.submitting, errorMessage: () => null),
    );
    try {
      await _inquiryRepository.submit(
        type: state.type,
        content: state.content.trim(),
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
