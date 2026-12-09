/// 분실 신고 접수 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [ApiLossReportRepository], [MockLossReportRepository]
abstract interface class LossReportRepository {
  /// 대여 [rentalId]의 우산을 잃어버렸다고 신고한다.
  Future<void> submit({required int rentalId, required String description});
}
