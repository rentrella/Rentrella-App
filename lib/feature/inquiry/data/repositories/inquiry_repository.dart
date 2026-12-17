/// 문의 접수 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [ApiInquiryRepository], [MockInquiryRepository]
abstract interface class InquiryRepository {
  Future<void> submit({required String content});
}
