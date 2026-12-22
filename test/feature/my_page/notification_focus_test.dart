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

    Future<void> open(int? focusId, {bool latest = false}) async {
      await tester.pumpWidget(
        RepositoryProvider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
          child: ScreenUtilInit(
            designSize: const Size(402, 872),
            builder: (_, _) => MaterialApp(
              home: NotificationScreen(focusId: focusId, focusLatest: latest),
            ),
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

  testWidgets('번호 없이 푸시로 들어오면 가장 최근 알림을 펼친다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> open({required bool latest, String? message}) async {
      await tester.pumpWidget(
        RepositoryProvider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
          child: ScreenUtilInit(
            designSize: const Size(402, 872),
            builder: (_, _) => MaterialApp(
              home: NotificationScreen(
                focusLatest: latest,
                focusMessage: message,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(latest: false);
    expect(find.textContaining('성공적으로 반납'), findsNothing);

    // 가장 최근 미확인 알림(id 1)이 펼쳐진다.
    await open(latest: true);
    expect(find.textContaining('성공적으로 반납'), findsOneWidget);

    // 푸시 본문과 같은 알림이 있으면 최근 알림 대신 그것을 펼친다.
    await open(latest: true, message: '서비스 안내 내용 ...');
    expect(find.textContaining('서비스 안내 내용'), findsWidgets);
    expect(find.textContaining('성공적으로 반납'), findsNothing);
  });
}
