part of 'notification_setting_bloc.dart';

final class NotificationSettingState extends Equatable {
  const NotificationSettingState({this.allowed = true, this.byUser = false});

  /// 알림 수신 허용 여부
  final bool allowed;

  /// 사용자가 스위치를 눌러 바뀐 값인지 (서버에서 받아 바뀐 값은 안내하지 않는다)
  final bool byUser;

  @override
  List<Object?> get props => [allowed, byUser];
}
