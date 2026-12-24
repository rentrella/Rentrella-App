import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/feature/loss_report/bloc/loss_report_bloc.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/feature/loss_report/data/repositories/mock_loss_report_repository.dart';

void main() {
  late MockLossReportRepository repository;

  LossReportBloc build() {
    repository = MockLossReportRepository();
    return LossReportBloc(lossReportRepository: repository, rentalId: 7);
  }

  blocTest<LossReportBloc, LossReportState>(
    '고르지 않고 신고하면 우산 분실로 접수된다',
    build: build,
    act: (bloc) => bloc.add(const LossReportSubmitted()),
    verify: (bloc) {
      expect(bloc.state.status, FormStatus.success);
      expect(repository.submitted.single, (
        rentalId: 7,
        category: LossReportCategory.umbrella,
      ));
    },
  );

  blocTest<LossReportBloc, LossReportState>(
    '열쇠를 고르면 열쇠 분실로 접수된다',
    build: build,
    act: (bloc) => bloc
      ..add(const LossReportCategorySelected(LossReportCategory.key))
      ..add(const LossReportSubmitted()),
    verify: (bloc) => expect(repository.submitted.single, (
      rentalId: 7,
      category: LossReportCategory.key,
    )),
  );
}
