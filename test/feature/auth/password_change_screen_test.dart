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

    expect(find.text('비밀번호 재설정'), findsOneWidget);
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

  testWidgets('키보드가 올라오면 제출 버튼도 스크롤로 키보드 위까지 올라온다', (tester) async {
    await openLogin(tester);
    // 라우터가 앞 테스트의 위치를 이어받으면 이미 재설정 화면이다.
    if (find.text('비밀번호를 잊었어요').evaluate().isNotEmpty) {
      await tester.tap(find.text('비밀번호를 잊었어요'));
      await tester.pumpAndSettle();
    }

    // 키보드가 화면 아래 300을 가린 상태
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    final bottom = tester.getBottomLeft(find.byType(SubmitButton)).dy;
    expect(bottom, lessThanOrEqualTo(872 - 300));
  });

  testWidgets('키보드가 올라온 채로 마지막 칸을 누르면 그 칸이 키보드 위에 보인다', (tester) async {
    await openLogin(tester);
    if (find.text('비밀번호를 잊었어요').evaluate().isNotEmpty) {
      await tester.tap(find.text('비밀번호를 잊었어요'));
      await tester.pumpAndSettle();
    }

    // 칸을 누르면 키보드가 올라온다. (눌렀을 때는 아직 칸이 보이는 자리다.)
    final confirm = find.byType(TextField).last;
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final rect = tester.getRect(confirm);
    expect(rect.bottom, lessThanOrEqualTo(872 - 300));
    expect(rect.top, greaterThanOrEqualTo(0));
    // 바로 아래의 제출 버튼도 키보드에 가리지 않는다.
    expect(
      tester.getBottomLeft(find.byType(SubmitButton)).dy,
      lessThanOrEqualTo(872 - 300),
    );
  });
}
