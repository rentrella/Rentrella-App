import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';

/// 홈 상단 알림 버튼의 빨간 점. 상태는 미확인 알림 개수다.
class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit({required this._notificationRepository}) : super(0);

  final NotificationRepository _notificationRepository;

  /// 미확인 알림 수를 다시 받는다. 실패하면 이전 값을 그대로 둔다.
  Future<void> refresh() async {
    try {
      final page = await _notificationRepository.fetchNotifications(page: 1);
      if (!isClosed) emit(page.unread);
    } on Exception {
      // 다음 주기에 다시 받는다.
    }
  }
}
