import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';

/// 문의 접수·조회 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [ApiInquiryRepository], [MockInquiryRepository]
abstract interface class InquiryRepository {
  Future<void> submit({required String content});

  /// 내가 남긴 문의 (최신순)
  Future<List<InquiryModel>> fetchMine();
}
