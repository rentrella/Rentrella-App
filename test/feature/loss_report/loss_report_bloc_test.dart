import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/feature/loss_report/bloc/loss_report_bloc.dart';
import 'package:rentrella/feature/loss_report/data/repositories/mock_loss_report_repository.dart';

void main() {
  late MockLossReportRepository repository;

  LossReportBloc build() {
    repository = MockLossReportRepository();
    return LossReportBloc(lossReportRepository: repository, rentalId: 7);
  }

  blocTest<LossReportBloc, LossReportState>(
    '경위가 비어 있으면 신고하지 않는다',
    build: build,
    act: (bloc) => bloc
      ..add(const LossReportDescriptionChanged('  '))
      ..add(const LossReportSubmitted()),
    verify: (bloc) {
      expect(bloc.state.canSubmit, isFalse);
      expect(repository.submitted, isEmpty);
    },
  );

  blocTest<LossReportBloc, LossReportState>(
    '경위를 신고하면 대여 id와 함께 접수되고 success가 된다',
    build: build,
    act: (bloc) => bloc
      ..add(const LossReportDescriptionChanged(' 버스에 두고 내렸어요 '))
      ..add(const LossReportSubmitted()),
    verify: (bloc) {
      expect(bloc.state.status, FormStatus.success);
      expect(repository.submitted.single, (
        rentalId: 7,
        description: '버스에 두고 내렸어요',
      ));
    },
  );
}
