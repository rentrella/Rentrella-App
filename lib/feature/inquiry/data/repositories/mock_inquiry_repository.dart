import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

/// 서버 연동 전 사용하는 목 구현체 — 접수한 문의를 메모리에만 쌓는다.
class MockInquiryRepository implements InquiryRepository {
  final submitted = <String>[];

  late final _items = <InquiryModel>[
    InquiryModel(
      id: 1,
      content: 'B-12 문이 안 열려요. 비밀번호를 맞게 입력했는데도 잠금이 해제되지 않아요.',
      createdAt: DateTime(2026, 9, 7, 14, 22),
    ),
    InquiryModel(
      id: 2,
      content: '우산 대여 기간을 연장할 수 있나요? 비 때문에 하루만 더 쓰고 싶어요.',
      createdAt: DateTime(2026, 9, 6, 10, 5),
      completedAt: DateTime(2026, 9, 6, 15, 40),
      answer: '대여 기간 연장은 지원하지 않아요. 반납 후 다시 대여해 주세요. 반납하면 바로 다시 빌릴 수 있어요.',
      answeredAt: DateTime(2026, 9, 6, 15, 40),
    ),
    InquiryModel(
      id: 3,
      content: '반납 처리가 안 돼서 연체로 표시돼요.',
      createdAt: DateTime(2026, 9, 3, 8, 12),
      completedAt: DateTime(2026, 9, 3, 12, 30),
    ),
  ];

  @override
  Future<void> submit({required String content}) async {
    submitted.add(content);
    _items.insert(
      0,
      InquiryModel(
        id: _items.length + 1,
        content: content,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<InquiryModel>> fetchMine() async => List.of(_items);
}
