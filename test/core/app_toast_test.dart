import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/app_toast.dart';

void main() {
  testWidgets('토스트는 잠깐 떴다 사라지고, 새 토스트가 이전 것을 대신한다', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 872),
        builder: (_, _) => MaterialApp(
          home: Builder(
            builder: (c) {
              context = c;
              return const Scaffold();
            },
          ),
        ),
      ),
    );

    AppToast.show(context, '우산을 대여했어요.', type: AppToastType.success);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('우산을 대여했어요.'), findsOneWidget);

    AppToast.show(context, '요청을 처리하지 못했어요.', type: AppToastType.error);
    await tester.pump();
    expect(find.text('우산을 대여했어요.'), findsNothing);
    expect(find.text('요청을 처리하지 못했어요.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(AppToast.duration);
    await tester.pump();
    expect(find.text('요청을 처리하지 못했어요.'), findsNothing);
  });
}
