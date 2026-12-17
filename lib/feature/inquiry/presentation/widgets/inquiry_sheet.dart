import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/sheet/text_input_sheet.dart';
import 'package:rentrella/feature/inquiry/bloc/inquiry_bloc.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

/// 문의하기 바텀시트 (홈 · 마이페이지에서 연다)
Future<void> showInquirySheet(BuildContext context) {
  final repository = context.read<InquiryRepository>();
  return TextInputSheet.show(
    context,
    (_) => BlocProvider(
      create: (_) => InquiryBloc(inquiryRepository: repository),
      child: const _InquirySheet(),
    ),
  );
}

class _InquirySheet extends StatelessWidget {
  const _InquirySheet();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<InquiryBloc>();

    return BlocConsumer<InquiryBloc, InquiryState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          Navigator.of(context).pop();
          AppToast.show(context, '문의가 접수됐어요.', type: AppToastType.success);
        } else if (state.status == FormStatus.failure) {
          AppToast.show(
            context,
            state.errorMessage ?? '문의를 접수하지 못했어요.',
            type: AppToastType.error,
          );
        }
      },
      builder: (context, state) => TextInputSheet(
        title: '문의하기',
        description: '우산 대여, 반납, 서비스 이용 중 궁금한 내용을 남겨주세요.',
        label: '문의 내용',
        hint: '문의할 내용을 입력해주세요.',
        maxLength: AppPolicy.inquiryMaxLength,
        length: state.content.characters.length,
        onChanged: (v) => bloc.add(InquiryContentChanged(v)),
        submitLabel: '문의 제출하기',
        onSubmit: state.canSubmit
            ? () => bloc.add(const InquirySubmitted())
            : null,
      ),
    );
  }
}
