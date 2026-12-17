import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/sheet/text_input_sheet.dart';
import 'package:rentrella/feature/loss_report/bloc/loss_report_bloc.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

/// 분실 신고 바텀시트 (마이페이지 "현재 상태" 카드의 신고 버튼)
///
/// [rentalId]는 `/umbrella/me`의 현재 대여 id.
Future<void> showLossReportSheet(
  BuildContext context, {
  required int rentalId,
}) {
  final repository = context.read<LossReportRepository>();
  return TextInputSheet.show(
    context,
    (_) => BlocProvider(
      create: (_) =>
          LossReportBloc(lossReportRepository: repository, rentalId: rentalId),
      child: const _LossReportSheet(),
    ),
  );
}

class _LossReportSheet extends StatelessWidget {
  const _LossReportSheet();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LossReportBloc>();

    return BlocConsumer<LossReportBloc, LossReportState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          Navigator.of(context).pop();
          AppToast.show(context, '분실 신고가 접수됐어요.', type: AppToastType.success);
        } else if (state.status == FormStatus.failure) {
          AppToast.show(
            context,
            state.errorMessage ?? '분실 신고를 접수하지 못했어요.',
            type: AppToastType.error,
          );
        }
      },
      builder: (context, state) => TextInputSheet(
        title: '분실 신고',
        description: '대여 중 우산을 잃어버렸다면 상황을 알려주세요.',
        label: '분실 경위',
        hint: '언제 어디서 잃어버렸는지 적어주세요.',
        maxLength: AppPolicy.lossReportMaxLength,
        length: state.description.characters.length,
        onChanged: (v) => bloc.add(LossReportDescriptionChanged(v)),
        submitLabel: '신고하기',
        submitColor: AppColors.danger,
        onSubmit: state.canSubmit
            ? () => bloc.add(const LossReportSubmitted())
            : null,
      ),
    );
  }
}
