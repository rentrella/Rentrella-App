import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';

/// 분실 신고 접수·조회 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [ApiLossReportRepository], [MockLossReportRepository]
abstract interface class LossReportRepository {
  /// 대여 [rentalId]의 우산이나 열쇠를 잃어버렸다고 신고한다.
  Future<void> submit({
    required int rentalId,
    required LossReportCategory category,
  });

  /// 내가 보낸 신고 목록. 최신순이다.
  Future<List<LossReportModel>> fetchMine();
}
