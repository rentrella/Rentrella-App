import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/main.dart';

void main() {
  testWidgets('홈: 상단 영역에 나의 대여 상태가 보이고, 문의하기 시트에서 문의를 접수한다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App(useMock: true));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 's12345');
    await tester.enterText(fields.at(1), 'abc12345');
    await tester.pump();
    await tester.tap(find.widgetWithText(SubmitButton, '로그인'));
    // 홈 날씨 배경은 반복 애니메이션이라 settle 대신 고정 시간만큼 진행
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // 목 데이터는 2번 우산을 내가 대여 중이다.
    expect(find.text('우산 #02 대여 중'), findsOneWidget);
    expect(find.text('반납하기'), findsWidgets);

    // 대여 중에는 반납하기 왼쪽에 잠금 버튼이 있고, 누르면 상태가 바뀐다.
    expect(find.text('잠금요청'), findsNothing);
    await tester.tap(find.text('잠금해제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('잠금요청'), findsOneWidget);
    expect(find.text('우산 잠금을 해제했어요.'), findsOneWidget);

    // 문의 내역 화면에서 "새 문의하기"로 바텀시트를 연다.
    await tester.tap(find.bySemanticsLabel('문의하기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('문의 내역'), findsOneWidget);
    expect(find.text('처리 중'), findsWidgets);

    await tester.tap(find.widgetWithText(SubmitButton, '새 문의하기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // 바텀시트에는 유형 칩이 없다.
    expect(find.text('문의 유형'), findsNothing);
    final submit = find.widgetWithText(SubmitButton, '문의 제출하기');
    expect(tester.widget<SubmitButton>(submit).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '비밀번호를 바꾸고 싶어요');
    await tester.pump();
    expect(find.text('13 / 2000'), findsOneWidget);

    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // 접수 후 시트가 닫히고 문의 내역이 다시 불러와진다.
    expect(find.text('문의 제출하기'), findsNothing);
    expect(find.text('비밀번호를 바꾸고 싶어요'), findsOneWidget);
    expect(find.text('문의가 접수됐어요.'), findsOneWidget);
  });
}
