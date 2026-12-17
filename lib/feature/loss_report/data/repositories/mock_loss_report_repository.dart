import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

/// 서버 없이 사용하는 목 구현체 — 접수한 신고를 메모리에만 쌓는다.
class MockLossReportRepository implements LossReportRepository {
  final submitted = <({int rentalId, String description})>[];

  @override
  Future<void> submit({
    required int rentalId,
    required String description,
  }) async => submitted.add((rentalId: rentalId, description: description));
}
