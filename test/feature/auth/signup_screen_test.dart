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

  testWidgets('회원가입: 약관 보기에서 동의하면 체크되고, 모두 채워야 가입 버튼이 켜진다', (tester) async {
    await openLogin(tester);
    await tester.tap(find.text('회원가입'));
    await tester.pumpAndSettle();

    expect(find.text('학교 이메일로 1분이면 가입할 수 있어요.'), findsOneWidget);
    expect(enabled(tester, '가입하기'), isFalse);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 's12345');
    // 인증번호를 받기 전에는 스팸함 안내가 없고, 받으면 인증번호 칸 아래에 나온다.
    expect(find.text('메일이 안 왔다면 스팸함을 확인해 주세요.'), findsNothing);
    await tester.pump();
    await tester.tap(find.text('인증번호 받기'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('메일이 안 왔다면 스팸함을 확인해 주세요.'), findsOneWidget);
    await tester.enterText(fields.at(1), MockAuthRepository.mockCode);
    await tester.enterText(fields.at(2), 'abc12345');
    await tester.enterText(fields.at(3), 'abc12345');
    await tester.pump();
    expect(find.textContaining('비밀번호가 일치해요.'), findsOneWidget);
    expect(enabled(tester, '가입하기'), isFalse);

    // 약관 내용을 열고 "동의하고 닫기"
    final view = find.text('보기').first;
    await tester.ensureVisible(view);
    await tester.pumpAndSettle();
    await tester.tap(view);
    await tester.pumpAndSettle();
    await tester.tap(find.text('동의하고 닫기'));
    await tester.pumpAndSettle();
    expect(enabled(tester, '가입하기'), isFalse);

    await tester.tap(find.text('약관 전체 동의'));
    await tester.pump();
    expect(enabled(tester, '가입하기'), isTrue);
  });

  testWidgets('회원가입: 인증번호를 받으면 남은 시간이 줄고, 끝나면 만료, 재발송하면 다시 센다', (tester) async {
    await openLogin(tester);
    await tester.tap(find.text('회원가입'));
    await tester.pumpAndSettle();

    expect(find.text('03:00'), findsNothing);
    await tester.enterText(find.byType(TextField).at(0), 's12345');
    await tester.pump();
    await tester.tap(find.text('인증번호 받기'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('03:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('02:59'), findsOneWidget);

    await tester.pump(const Duration(seconds: 179));
    expect(find.text('만료'), findsOneWidget);

    await tester.tap(find.text('재발송'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('03:00'), findsOneWidget);
    expect(find.text('만료'), findsNothing);

    // 화면을 닫기 전에 남은 타이머를 정리한다.
    await tester.pumpWidget(const SizedBox());
  });
}
