import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/feature/my_page/data/repositories/mock_notification_repository.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';
import 'package:rentrella/feature/my_page/presentation/screens/notification_screen.dart';

void main() {
  for (final c in [
    ('반납 완료', '우산 #01을 성공적으로 반납했어요!', '성공적으로 반납'),
    ('연체', '우산 #01의 반납을 3시간 동안 지체했어요.\n패널티 ... 를 받을 예정이에요.', '패널티'),
    ('서비스', '서비스 안내 내용 ...', '서비스 안내 내용'),
  ]) {
    testWidgets('${c.$1} 푸시 본문으로 펼침', (tester) async {
      tester.view.physicalSize = const Size(402, 872);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepositoryProvider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
          child: ScreenUtilInit(
            designSize: const Size(402, 872),
            builder: (_, _) => MaterialApp(
              home: NotificationScreen(focusLatest: true, focusMessage: c.$2),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(c.$3), findsOneWidget);
    });
  }
}
