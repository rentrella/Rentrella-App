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

  testWidgets('비밀번호 재설정: 한 화면에서 인증번호를 받고 모두 채워야 바꿀 수 있다', (tester) async {
    await openLogin(tester);
    await tester.tap(find.text('비밀번호를 잊었어요'));
    await tester.pumpAndSettle();

    expect(find.text('비밀번호를\n다시 만들어요'), findsOneWidget);
    expect(find.text('메일이 안 왔다면 스팸함을 확인해 주세요.'), findsNothing);
    expect(enabled(tester, '비밀번호 바꾸기'), isFalse);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 's12345');
    await tester.pump();
    await tester.tap(find.text('인증번호 받기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // 남은 시간이 1초씩 줄어들고 스팸함 안내가 나온다
    expect(find.text('02:59'), findsOneWidget);
    expect(find.text('메일이 안 왔다면 스팸함을 확인해 주세요.'), findsOneWidget);

    await tester.enterText(fields.at(1), MockAuthRepository.mockCode);
    await tester.enterText(fields.at(2), 'abc12345');
    await tester.enterText(fields.at(3), 'abc12345');
    await tester.pump();
    expect(find.textContaining('비밀번호가 일치해요.'), findsOneWidget);
    expect(enabled(tester, '비밀번호 바꾸기'), isTrue);
  });
}
