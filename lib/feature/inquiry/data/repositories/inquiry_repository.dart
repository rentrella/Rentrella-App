import 'package:rentrella/feature/inquiry/inquiry_type.dart';

/// 문의 접수 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [MockInquiryRepository]
abstract interface class InquiryRepository {
  Future<void> submit({required InquiryType type, required String content});
}
