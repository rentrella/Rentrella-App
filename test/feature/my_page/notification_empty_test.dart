import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/empty_state.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';
import 'package:rentrella/feature/my_page/data/repositories/mock_notification_repository.dart';
import 'package:rentrella/feature/my_page/data/repositories/notification_repository.dart';
import 'package:rentrella/feature/my_page/presentation/screens/notification_screen.dart';

class _EmptyRepository extends MockNotificationRepository {
  @override
  Future<NotificationPage> fetchNotifications({required int page}) async =>
      const NotificationPage(
        items: [],
        page: 1,
        lastPage: 1,
        total: 0,
        unread: 0,
      );
}

void main() {
  testWidgets('알림이 하나도 없으면 아이콘과 안내 문구를 보여준다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RepositoryProvider<NotificationRepository>(
        create: (_) => _EmptyRepository(),
        child: ScreenUtilInit(
          designSize: const Size(402, 872),
          builder: (_, _) => const MaterialApp(home: NotificationScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('새로운 알림이 없어요'), findsOneWidget);

    // 분류 탭을 바꿔도 같은 빈 화면이다.
    await tester.tap(find.text('서비스'));
    await tester.pumpAndSettle();
    expect(find.text('새로운 알림이 없어요'), findsOneWidget);
  });
}
