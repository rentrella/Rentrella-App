import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/repositories/mock_umbrella_repository.dart';
import 'package:rentrella/feature/home/data/repositories/mock_weather_repository.dart';
import 'package:rentrella/feature/home/presentation/screens/home_screen.dart';

class _CountingRepository extends MockUmbrellaRepository {
  int fetches = 0;

  @override
  Future<MyRentalModel> fetchMyRental() {
    fetches++;
    return super.fetchMyRental();
  }
}

void main() {
  testWidgets('홈을 맨 위에서 충분히 당겼다 놓으면 다시 불러온다', (tester) async {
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
          home: BlocProvider.value(value: bloc, child: const HomeScreen()),
        ),
      ),
    );
    // 날씨 배경이 반복 애니메이션이라 settle 대신 고정 시간만큼 진행
    await tester.pump(const Duration(seconds: 1));
    expect(repository.fetches, 1);

    final list = find.byType(CustomScrollView);
    await tester.drag(list, const Offset(0, 40));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.fetches, 1);

    await tester.drag(list, const Offset(0, 400));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.fetches, 2);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
