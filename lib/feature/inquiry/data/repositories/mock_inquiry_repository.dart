import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

/// 서버 연동 전 사용하는 목 구현체 — 접수한 문의를 메모리에만 쌓는다.
class MockInquiryRepository implements InquiryRepository {
  final submitted = <String>[];

  @override
  Future<void> submit({required String content}) async =>
      submitted.add(content);
}
