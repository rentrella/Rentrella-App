import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/inputs/app_switch.dart';
import 'package:rentrella/main.dart';

void main() {
  testWidgets('알림 화면의 분류 탭, 마이페이지의 현재 상태·알림 받기·로그아웃', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // 홈 날씨 배경은 반복 애니메이션이라 settle 대신 고정 시간만큼 진행
    Future<void> wait() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    await tester.pumpWidget(const App(useMock: true));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 's12345');
    await tester.enterText(fields.at(1), 'abc12345');
    await tester.pump();
    await tester.tap(find.widgetWithText(SubmitButton, '로그인'));
    await wait();

    // 알림
    await tester.tap(find.bySemanticsLabel('알림'));
    await wait();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('문의 처리 완료'), findsOneWidget);

    await tester.tap(find.text('대여·반납'));
    await wait();
    expect(find.text('문의 처리 완료'), findsNothing);
    expect(find.text('서비스 안내'), findsNothing);

    await tester.tap(find.text('모두 읽음'));
    await wait();
    await tester.tap(find.text('미확인'));
    await wait();
    expect(find.text('알림이 없어요.'), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await wait();

    // 마이페이지
    await tester.tap(find.bySemanticsLabel('마이페이지'));
    await wait();
    expect(find.text('우산 #02 대여 중'), findsOneWidget);

    // 메뉴의 알림 내역 → 알림 화면 → 뒤로 가면 마이페이지
    await tester.tap(find.text('알림 내역'));
    await wait();
    expect(find.text('문의 처리 완료'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로 가기'));
    await wait();

    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
    await tester.tap(find.text('알림 받기'));
    await wait();
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isFalse);

    await tester.tap(find.text('반납하기'));
    await wait();
    // 목 데이터에는 내가 연체 중인 5번 우산이 남아 있다.
    expect(find.text('우산 #05 연체 중'), findsOneWidget);

    await tester.tap(find.text('로그아웃'));
    await wait();
    await tester.tap(find.widgetWithText(SubmitButton, '로그아웃'));
    await tester.pumpAndSettle();
    expect(find.text('학교 계정으로 우산을 빌리고 반납해요.'), findsOneWidget);
  });
}
