import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/push/push_registrar.dart';
import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';
import 'package:rentrella/feature/inquiry/data/repositories/mock_inquiry_repository.dart';
import 'package:rentrella/feature/inquiry/presentation/screens/inquiry_history_screen.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';
import 'package:rentrella/feature/loss_report/data/repositories/mock_loss_report_repository.dart';

void main() {
  test('쿼리와 푸시 데이터에서 문의·신고 번호를 읽는다', () {
    expect(
      HistoryFocus.fromQuery({'type': 'inquiry', 'id': '2'}),
      const HistoryFocus(report: false, id: 2),
    );
    expect(HistoryFocus.fromQuery({'type': 'report', 'id': '5'})?.query, {
      'type': 'report',
      'id': '5',
    });
    expect(HistoryFocus.fromQuery({'type': 'x', 'id': '2'}), isNull);
    expect(HistoryFocus.fromQuery({'type': 'inquiry'})?.id, isNull);

    expect(
      pushTargetOf({'inquiryId': '7', 'type': 'INQUIRY_ANSWERED'}).history,
      const HistoryFocus(report: false, id: 7),
    );
    expect(
      pushTargetOf({'lossReportId': 3}).history,
      const HistoryFocus(report: true, id: 3),
    );
    // 문의가 아닌 푸시는 알림 화면으로 간다.
    final other = pushTargetOf({'type': 'OVERDUE', 'notificationId': '12'});
    expect(other.history, isNull);
    expect(other.notificationId, 12);
  });

  testWidgets('알림에서 넘어오면 가리킨 문의가 펼쳐져 답변이 보인다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const answer = '대여 기간 연장은 지원하지 않아요.';
    Future<void> open(HistoryFocus? focus) async {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<InquiryRepository>(
              create: (_) => MockInquiryRepository(),
            ),
            RepositoryProvider<LossReportRepository>(
              create: (_) => MockLossReportRepository(),
            ),
          ],
          child: ScreenUtilInit(
            designSize: const Size(402, 872),
            builder: (_, _) =>
                MaterialApp(home: InquiryHistoryScreen(focus: focus)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(null);
    expect(find.textContaining(answer), findsNothing);

    await open(const HistoryFocus(report: false, id: 2));
    expect(find.textContaining(answer), findsOneWidget);

    // 번호 없이 오면 가장 최근에 답변된 문의
    await open(const HistoryFocus(report: false));
    expect(find.textContaining(answer), findsOneWidget);
  });
}
