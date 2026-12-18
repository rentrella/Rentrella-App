import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/sheet/sheet_frame.dart';
import 'package:rentrella/core/widgets/sheet/text_input_sheet.dart';
import 'package:rentrella/feature/loss_report/bloc/loss_report_bloc.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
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
      builder: (context, state) => SheetFrame(
        title: '분실 신고',
        description: '잃어버린 물건을 선택해주세요.',
        children: [
          Row(
            spacing: AppSpacing.s10,
            children: [
              for (final category in LossReportCategory.values)
                Expanded(
                  child: _CategoryCard(
                    category: category,
                    selected: state.category == category,
                    onTap: () => bloc.add(LossReportCategorySelected(category)),
                  ),
                ),
            ],
          ),
          SubmitButton.small(
            title: '신고하기',
            color: AppColors.danger,
            onPressed: state.canSubmit
                ? () => bloc.add(const LossReportSubmitted())
                : null,
          ),
        ],
      ),
    );
  }
}

/// 우산·열쇠 중 하나를 고르는 카드
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final LossReportCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (category) {
      LossReportCategory.umbrella => (AppIcon.umbrellaOpen, AppColors.primary),
      LossReportCategory.key => (AppIcon.key, AppColors.o_2),
    };

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? AppColors.chipBlue : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(AppRadius.r12),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.subL_3,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: .symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s20,
            ),
            child: Column(
              spacing: AppSpacing.s12,
              children: [
                Container(
                  padding: .all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: .circular(AppRadius.r12),
                  ),
                  child: icon.icon(size: 28.r, color: AppColors.white),
                ),
                Text(
                  category.label,
                  style: AppTextStyle.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: AppSize.s20,
                  color: selected ? AppColors.primary : AppColors.subL_1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
