part of 'notification_history_bloc.dart';

sealed class NotificationHistoryEvent extends Equatable {
  const NotificationHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class NotificationHistoryStarted extends NotificationHistoryEvent {
  const NotificationHistoryStarted({this.focusId});

  /// 푸시를 눌러 들어왔을 때 보여 줄 알림. 있으면 그 알림이 든 페이지를 연다.
  final int? focusId;

  @override
  List<Object?> get props => [focusId];
}

final class NotificationHistoryPageChanged extends NotificationHistoryEvent {
  const NotificationHistoryPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

/// 알림 카드를 펼쳤을 때
final class NotificationHistoryOpened extends NotificationHistoryEvent {
  const NotificationHistoryOpened(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class NotificationHistoryReadAllRequested
    extends NotificationHistoryEvent {
  const NotificationHistoryReadAllRequested();
}

final class NotificationHistoryDeleteReadRequested
    extends NotificationHistoryEvent {
  const NotificationHistoryDeleteReadRequested();
}
