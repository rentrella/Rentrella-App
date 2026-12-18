import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

/// 서버 없이 사용하는 목 구현체 — 접수한 신고를 메모리에만 쌓는다.
class MockLossReportRepository implements LossReportRepository {
  final submitted = <({int rentalId, LossReportCategory category})>[];

  final List<LossReportModel> _items = [
    LossReportModel(
      id: 1,
      deviceId: 3,
      description: '점심시간에 급식실 앞에 두고 왔는데 없어졌어요.',
      status: LossReportStatus.resolved,
      createdAt: DateTime(2026, 9, 3, 13, 10),
      resolvedAt: DateTime(2026, 9, 4, 9, 30),
      resolutionNote: '분실물 보관함에서 찾았어요.',
    ),
  ];

  @override
  Future<void> submit({
    required int rentalId,
    required LossReportCategory category,
  }) async {
    submitted.add((rentalId: rentalId, category: category));
    _items.insert(
      0,
      LossReportModel(
        id: _items.length + 1,
        deviceId: rentalId,
        description: '${category.label} 분실 신고',
        isKey: category == LossReportCategory.key,
        status: LossReportStatus.open,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<LossReportModel>> fetchMine() async => List.of(_items);
}
