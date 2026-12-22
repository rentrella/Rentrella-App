import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/feature/my_page/data/repositories/mock_notification_repository.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';
import 'package:rentrella/feature/my_page/presentation/screens/notification_screen.dart';

void main() {
  testWidgets('푸시로 가리킨 알림이 다른 페이지에 있어도 찾아 펼친다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> open(int? focusId) async {
      await tester.pumpWidget(
        RepositoryProvider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
          child: ScreenUtilInit(
            designSize: const Size(402, 872),
            builder: (_, _) =>
                MaterialApp(home: NotificationScreen(focusId: focusId)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(null);
    expect(find.textContaining('패널티'), findsNothing);

    // 목 데이터에서 id 6은 연체 알림이고 첫 페이지(5개) 밖에 있다.
    await open(6);
    expect(find.textContaining('패널티'), findsOneWidget);
  });
}
