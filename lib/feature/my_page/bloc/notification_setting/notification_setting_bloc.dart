import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';

part 'notification_setting_event.dart';
part 'notification_setting_state.dart';

class NotificationSettingBloc
    extends Bloc<NotificationSettingEvent, NotificationSettingState> {
  NotificationSettingBloc({required this._notificationRepository})
    : super(const NotificationSettingState()) {
    on<NotificationSettingStarted>((e, emit) async {
      final changes = _changes;
      try {
        final allowed = await _notificationRepository.fetchAllowed();
        // 받는 사이에 사용자가 바꿨으면 이전 값이라 버린다.
        if (changes != _changes) return;
        emit(NotificationSettingState(allowed: allowed));
      } on Exception {
        // 조회 실패 시 기본값 유지
      }
    });
    on<NotificationSettingChanged>((e, emit) async {
      if (e.allowed == state.allowed) return;
      _changes++;
      final previous = state.allowed;
      emit(NotificationSettingState(allowed: e.allowed, byUser: true));
      try {
        await _notificationRepository.updateAllowed(e.allowed);
      } catch (_) {
        // 저장 실패 시 이전 값으로 되돌림
        emit(NotificationSettingState(allowed: previous, byUser: true));
      }
    });
  }

  final NotificationRepository _notificationRepository;

  /// 사용자가 바꾼 횟수
  int _changes = 0;
}
