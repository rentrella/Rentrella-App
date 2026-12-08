import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/feature/inquiry/bloc/inquiry_bloc.dart';
import 'package:rentrella/feature/inquiry/data/repositories/mock_inquiry_repository.dart';
import 'package:rentrella/feature/inquiry/inquiry_type.dart';

void main() {
  late MockInquiryRepository repository;

  InquiryBloc build() {
    repository = MockInquiryRepository();
    return InquiryBloc(inquiryRepository: repository);
  }

  blocTest<InquiryBloc, InquiryState>(
    '내용이 비어 있으면 제출하지 않는다',
    build: build,
    act: (bloc) => bloc
      ..add(const InquiryContentChanged('   '))
      ..add(const InquirySubmitted()),
    verify: (bloc) {
      expect(bloc.state.canSubmit, isFalse);
      expect(bloc.state.status, FormStatus.initial);
      expect(repository.submitted, isEmpty);
    },
  );

  blocTest<InquiryBloc, InquiryState>(
    '유형과 내용을 접수하면 success가 된다',
    build: build,
    act: (bloc) => bloc
      ..add(const InquiryTypeChanged(InquiryType.account))
      ..add(const InquiryContentChanged(' 비밀번호를 바꾸고 싶어요 '))
      ..add(const InquirySubmitted()),
    verify: (bloc) {
      expect(bloc.state.status, FormStatus.success);
      expect(repository.submitted.single, (
        type: InquiryType.account,
        content: '비밀번호를 바꾸고 싶어요',
      ));
    },
  );
}
