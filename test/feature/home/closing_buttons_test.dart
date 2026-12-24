import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/presentation/widgets/umbrella_card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, ClosingInfo closing) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 872),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 175,
                height: UmbrellaCard.height,
                child: UmbrellaCard.formMode(
                  const UmbrellaModel(id: 1, status: UmbrellaStatus.ready),
                  blocked: false,
                  onBorrow: () {},
                  onReturn: () {},
                  closing: closing,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('우산 카드: 요청 직후에는 로딩과 "여는 중"이 한 줄로 보인다', (tester) async {
    await pumpCard(
      tester,
      ClosingInfo(
        openingUntil: DateTime.now().add(const Duration(seconds: 30)),
      ),
    );

    expect(find.text('보관함을 여는 중이에요'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('우산 카드: 시각이 지나도 서버가 닫는 중이면 "닫는 중"', (tester) async {
    await pumpCard(
      tester,
      ClosingInfo(
        closesAt: DateTime.now().subtract(const Duration(seconds: 5)),
        closing: true,
      ),
    );

    expect(find.text('보관함을 닫는 중이에요'), findsOneWidget);
    expect(find.text('대여하기'), findsNothing);
  });

  testWidgets('우산 카드: 닫는 시각이 오면 카운트다운만 보인다', (tester) async {
    await pumpCard(
      tester,
      ClosingInfo(
        closesAt: DateTime.now().add(const Duration(seconds: 30)),
        closing: true,
      ),
    );

    expect(find.textContaining('초 후 잠겨요'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
