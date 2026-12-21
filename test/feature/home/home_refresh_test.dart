import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/repositories/mock_umbrella_repository.dart';
import 'package:rentrella/feature/home/data/repositories/mock_weather_repository.dart';
import 'package:rentrella/feature/home/presentation/screens/home_screen.dart';
import 'package:rentrella/feature/my_page/bloc/notification_badge/notification_badge_cubit.dart';
import 'package:rentrella/feature/my_page/data/repositories/mock_notification_repository.dart';

class _CountingRepository extends MockUmbrellaRepository {
  int fetches = 0;

  /// 설정하면 조회가 이 신호를 기다린다.
  Completer<void>? gate;

  @override
  Future<MyRentalModel> fetchMyRental() async {
    fetches++;
    await gate?.future;
    return super.fetchMyRental();
  }
}

void main() {
  testWidgets('홈을 맨 위에서 충분히 당기면 새로고침 표시가 끝날 때까지 보이고 다시 불러온다', (tester) async {
    tester.view.physicalSize = const Size(402, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _CountingRepository();
    final bloc = HomeBloc(
      umbrellaRepository: repository,
      weatherRepository: MockWeatherRepository(),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 872),
        builder: (_, _) => MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: bloc),
              BlocProvider(
                create: (_) => NotificationBadgeCubit(
                  notificationRepository: MockNotificationRepository(),
                ),
              ),
            ],
            child: const HomeScreen(),
          ),
        ),
      ),
    );
    // 날씨 배경이 반복 애니메이션이라 settle 대신 고정 시간만큼 진행
    await tester.pump(const Duration(seconds: 1));
    expect(repository.fetches, 1);

    final list = find.byType(CustomScrollView);
    repository.gate = Completer<void>();
    await tester.drag(list, const Offset(0, 500));
    // 놓은 뒤 되돌아오는 움직임을 프레임 단위로 진행
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(repository.fetches, 2);
    // 불러오는 동안은 표시가 남아 있다가
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);

    // 끝나면 사라진다.
    repository.gate!.complete();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });
}
