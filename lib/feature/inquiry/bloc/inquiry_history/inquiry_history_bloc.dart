import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

part 'inquiry_history_event.dart';
part 'inquiry_history_state.dart';

class InquiryHistoryBloc
    extends Bloc<InquiryHistoryEvent, InquiryHistoryState> {
  InquiryHistoryBloc({
    required this._inquiryRepository,
    required this._lossReportRepository,
  }) : super(const InquiryHistoryState()) {
    on<InquiryHistoryStarted>(_onStarted);
  }

  final InquiryRepository _inquiryRepository;
  final LossReportRepository _lossReportRepository;

  Future<void> _onStarted(
    InquiryHistoryStarted event,
    Emitter<InquiryHistoryState> emit,
  ) async {
    emit(state.copyWith(status: LoadStatus.loading, errorMessage: () => null));
    String? error;
    // 한쪽 조회가 실패해도 나머지는 보여준다.
    Future<List<HistoryEntry>> load(
      Future<List<HistoryEntry>> Function() fetch,
    ) async {
      try {
        return await fetch();
      } on ApiException catch (e) {
        error ??= e.message;
        return const [];
      }
    }

    final results = await Future.wait([
      load(
        () async => [
          for (final e in await _inquiryRepository.fetchMine())
            HistoryEntry.inquiry(e),
        ],
      ),
      load(
        () async => [
          for (final e in await _lossReportRepository.fetchMine())
            HistoryEntry.lossReport(e),
        ],
      ),
    ]);
    final items = [for (final list in results) ...list]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(
      state.copyWith(
        status: error == null ? LoadStatus.success : LoadStatus.failure,
        items: items,
        errorMessage: () => error,
      ),
    );
  }
}
