import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/enum/load_status.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';

part 'notification_history_event.dart';
part 'notification_history_state.dart';

class NotificationHistoryBloc
    extends Bloc<NotificationHistoryEvent, NotificationHistoryState> {
  NotificationHistoryBloc({required this._notificationRepository})
    : super(const NotificationHistoryState()) {
    on<NotificationHistoryStarted>(
      (e, emit) => _load(emit, page: 1, focusId: e.focusId),
    );
    on<NotificationHistoryPageChanged>((e, emit) => _load(emit, page: e.page));
    on<NotificationHistoryOpened>((e, emit) async {
      if (!state.items.any((item) => item.id == e.id && !item.read)) return;
      try {
        await _notificationRepository.read(e.id);
      } on Exception {
        return; // 실패하면 미확인으로 남겨 두고 다음에 다시 시도한다.
      }
      emit(state.withRead(e.id));
    });
    on<NotificationHistoryReadAllRequested>((e, emit) async {
      try {
        await _notificationRepository.readAll();
      } on Exception {
        // 실패하면 아래에서 다시 불러온 상태 그대로 둔다.
      }
      await _load(emit, page: state.page);
    });
    on<NotificationHistoryDeleteReadRequested>((e, emit) async {
      try {
        await _notificationRepository.deleteRead();
      } on Exception {
        // 실패하면 아래에서 다시 불러온 상태 그대로 둔다.
      }
      await _load(emit, page: state.page);
    });
  }

  final NotificationRepository _notificationRepository;

  Future<void> _load(
    Emitter<NotificationHistoryState> emit, {
    required int page,
    int? focusId,
  }) async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      var result = await _notificationRepository.fetchNotifications(page: page);
      // 가리킨 알림이 다른 페이지에 있으면 그 페이지를 찾아 연다.
      while (focusId != null &&
          !result.items.any((e) => e.id == focusId) &&
          result.page < result.lastPage) {
        result = await _notificationRepository.fetchNotifications(
          page: result.page + 1,
        );
      }
      emit(state.withPage(result));
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }
}
