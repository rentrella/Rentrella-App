import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/buttons/primary_button.dart';
import 'package:rentrella/core/widgets/umbrella/umbrella_status_chip.dart';
import 'package:rentrella/core/widgets/umbrella/umbrella_status_icon.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/presentation/widgets/borrow_dialog.dart';

/// 우산 목록 카드 (2열 그리드)
class UmbrellaCard extends StatelessWidget {
  const UmbrellaCard._({
    required this.title,
    required this.content,
    required this.status,
    this.blocked = false,
    this.onBorrow,
    this.onReturn,
    this.closing,
  });

  factory UmbrellaCard.formMode(
    UmbrellaModel model, {
    VoidCallback? onBorrow,
    VoidCallback? onReturn,
    ClosingInfo? closing,
    bool blocked = false,
  }) => UmbrellaCard._(
    title: '우산 #${NumberFormat('00').format(model.id)}',
    content: switch (model.status) {
      UmbrellaStatus.ready =>
        blocked ? '현재 우산 대여가 가능하지 않아요.' : '현재 우산 대여가 가능해요.',
      UmbrellaStatus.rentingByMe => '현재 우산 대여중에 있어요.',
      UmbrellaStatus.rented =>
        '${model.user == null ? '다른 학생이' : '${model.user}님께서'} 우산을 사용하고 있어요.',
      UmbrellaStatus.overdue =>
        '${model.user == null ? '' : '${model.user}님의 '}반납이 지연되고 있어요.',
      UmbrellaStatus.overdueByMe => '우산을 반납하지 않아 연체 되었어요.',
      UmbrellaStatus.unavailable => model.message ?? '현재 우산 대여가 가능하지 않아요.',
      UmbrellaStatus.broken => model.message ?? '우산이 파손되어 사용할 수 없어요.',
    },
    status: model.status,
    blocked: blocked && model.status == UmbrellaStatus.ready,
    onBorrow: onBorrow,
    onReturn: onReturn,
    closing: closing,
  );

  final String title;
  final String content;
  final UmbrellaStatus status;

  /// 이미 내가 빌린 우산이 있어 이 칸은 빌릴 수 없다. 우산 모양은 그대로 두고
  /// 칩은 "대여불가", 버튼은 비활성으로 보여준다.
  final bool blocked;

  /// 대여 다이얼로그에서 "대여하기"를 눌렀을 때
  final VoidCallback? onBorrow;

  /// "반납하기"를 눌렀을 때
  final VoidCallback? onReturn;

  /// 이 칸이 자동으로 닫히는 예정 시각. 닫히기 전에는 반납·대여 대신 잠금 카운트다운을 보여준다.
  final ClosingInfo? closing;

  /// 그리드에서 쓰는 카드 높이
  static double get height => 156.r;

  /// 내가 누를 수 있는 카드인지 (아니면 아이콘과 제목을 흐리게 한다)
  bool get _active =>
      !blocked &&
      switch (status) {
        UmbrellaStatus.ready ||
        UmbrellaStatus.rentingByMe ||
        UmbrellaStatus.overdueByMe => true,
        _ => false,
      };

  Color? get _btnColor => switch (status) {
    UmbrellaStatus.ready => AppColors.primary,
    UmbrellaStatus.rentingByMe => AppColors.g_2,
    UmbrellaStatus.overdueByMe => AppColors.r_2,
    _ => null,
  };

  String get _btnLabel => switch (status) {
    UmbrellaStatus.rentingByMe || UmbrellaStatus.overdueByMe => '반납하기',
    _ => '대여하기',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(AppRadius.r12),
        boxShadow: AppShadow.cardApp,
      ),
      padding: EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Opacity(
                opacity: _active ? 1 : 0.6,
                child: UmbrellaStatusIcon.fromStatus(
                  status,
                  size: AppSize.s14,
                  pad: AppSpacing.s6,
                  radius: AppRadius.r8,
                ),
              ),
              UmbrellaStatusChip.fromStatus(
                blocked ? UmbrellaStatus.unavailable : status,
                small: true,
              ),
            ],
          ),
          AppSpacing.s6.gapH,
          Text(
            title,
            maxLines: 1,
            style: AppTextStyle.input.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: _active ? AppColors.text : AppColors.textMuted,
            ),
          ),
          AppSpacing.s6.gapH,
          Expanded(
            child: Text(
              content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.micro.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
          ),
          AppSpacing.s6.gapH,
          ClosingCountdown(
            info: switch (status) {
              UmbrellaStatus.rentingByMe ||
              UmbrellaStatus.overdueByMe => closing,
              UmbrellaStatus.ready => blocked ? null : closing,
              _ => null,
            },
            builder: (context, phase, seconds) => phase != ClosingPhase.idle
                ? PrimaryButton(
                    label: phase.label(seconds, short: true),
                    loading: phase != ClosingPhase.counting,
                    labelSize: phase == ClosingPhase.counting ? null : 11.sp,
                    onPressed: null,
                  )
                : PrimaryButton(
                    onPressed: blocked
                        ? null
                        : switch (status) {
                            UmbrellaStatus.ready => () => BorrowDialog.show(
                              context,
                              umbrella: title,
                              onBorrow: onBorrow,
                            ),
                            UmbrellaStatus.rentingByMe ||
                            UmbrellaStatus.overdueByMe => onReturn,
                            _ => null,
                          },
                    label: _btnLabel,
                    background: _btnColor,
                  ),
          ),
        ],
      ),
    );
  }
}
