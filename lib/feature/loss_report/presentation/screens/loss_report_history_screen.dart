import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/feature/loss_report/bloc/loss_report_history/loss_report_history_bloc.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';

/// 분실 신고 내역 (마이페이지에서 진입). 시안이 없어 문의 내역 카드 모양을 따른다.
class LossReportHistoryScreen extends StatelessWidget {
  const LossReportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          LossReportHistoryBloc(lossReportRepository: context.read())
            ..add(const LossReportHistoryStarted()),
      child: BlocConsumer<LossReportHistoryBloc, LossReportHistoryState>(
        listenWhen: (prev, curr) =>
            curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
        listener: (context, state) => AppToast.show(
          context,
          state.errorMessage!,
          type: AppToastType.error,
        ),
        builder: (context, state) => BaseScaffold(
          backgroundColor: AppColors.white,
          appBar: const AppBackBar(title: '분실 신고 내역'),
          body: ColoredBox(
            color: AppColors.surfaceSub,
            child: state.items.isNotEmpty
                ? ListView.separated(
                    padding: EdgeInsets.all(AppSpacing.s16),
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) => AppSpacing.s10.gapH,
                    itemBuilder: (context, i) =>
                        _ReportCard(model: state.items[i]),
                  )
                : Center(
                    child: state.status.isLoading
                        ? null
                        : Text(
                            '분실 신고한 내역이 없어요.',
                            style: AppTextStyle.caption.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.model});

  final LossReportModel model;

  static final _format = DateFormat('yyyy-MM-dd HH:mm');

  @override
  Widget build(BuildContext context) {
    final resolved = model.status == LossReportStatus.resolved;
    final target = model.isKey ? '키' : '우산';
    final dateStyle = AppTextStyle.micro.copyWith(
      fontWeight: FontWeight.w400,
      fontSize: 11.sp,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(AppRadius.r12),
        border: .all(color: AppColors.cardBorder),
        boxShadow: const [AppShadow.soft],
      ),
      padding: .symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.s10,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                model.deviceId == null
                    ? '$target 분실'
                    : '$target #${NumberFormat('00').format(model.deviceId)} 분실',
                style: AppTextStyle.label.copyWith(fontWeight: FontWeight.w700),
              ),
              Container(
                padding: .symmetric(horizontal: 7.r, vertical: AppSpacing.s2),
                decoration: BoxDecoration(
                  color: resolved ? AppColors.g_3 : AppColors.pendingSoft,
                  borderRadius: .circular(18.r),
                ),
                child: Text(
                  model.status.label,
                  style: AppTextStyle.micro.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: resolved ? AppColors.g_2 : AppColors.pending,
                  ),
                ),
              ),
            ],
          ),
          Text(
            model.description,
            style: AppTextStyle.label.copyWith(
              fontWeight: FontWeight.w500,
              height: 1.6,
            ),
          ),
          Wrap(
            spacing: AppSpacing.s10,
            children: [
              Text(
                '접수 ${_format.format(model.createdAt)}',
                style: dateStyle.copyWith(color: AppColors.subL_1),
              ),
              if (model.resolvedAt != null)
                Text(
                  '해결 ${_format.format(model.resolvedAt!)}',
                  style: dateStyle.copyWith(color: AppColors.g_2),
                ),
            ],
          ),
          if (model.resolutionNote?.isNotEmpty ?? false)
            Container(
              padding: .symmetric(horizontal: 14.r, vertical: AppSpacing.s12),
              decoration: BoxDecoration(
                color: AppColors.answerBox,
                borderRadius: .circular(10.r),
              ),
              child: Text(
                '관리자 메모: ${model.resolutionNote}',
                style: AppTextStyle.caption.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
