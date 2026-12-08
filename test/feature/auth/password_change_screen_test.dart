import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/feature/auth/core/data/repositories/mock_auth_repository.dart';
import 'package:rentrella/main.dart';

void main() {
  Future<void> openLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App(useMock: true));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<SubmitButton>(find.widgetWithText(SubmitButton, label))
          .onPressed !=
      null;

  testWidgets('비밀번호 재설정: 이메일 인증 후 새 비밀번호 단계로 넘어간다', (tester) async {
    await openLogin(tester);
    await tester.tap(find.text('비밀번호를 잊었어요'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 2 · 이메일 인증'), findsOneWidget);
    expect(enabled(tester, '인증번호 받기'), isFalse);

    await tester.enterText(find.byType(TextField).first, 's12345');
    await tester.pump();
    await tester.tap(find.widgetWithText(SubmitButton, '인증번호 받기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // 남은 시간이 1초씩 줄어든다
    expect(find.text('04:59'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).at(1),
      MockAuthRepository.mockCode,
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(SubmitButton, '확인'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('2 / 2 · 새 비밀번호'), findsOneWidget);
    expect(find.widgetWithText(SubmitButton, '비밀번호 바꾸기'), findsOneWidget);
  });
}
