import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';
import 'package:rentrella/core/widgets/buttons/primary_button.dart';
import 'package:rentrella/core/widgets/umbrella/umbrella_status_chip.dart';
import 'package:rentrella/core/widgets/umbrella/umbrella_status_icon.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/section_card.dart';

/// 마이페이지 "현재 상태" 카드
///
/// [status]는 나의 상태: `ready`, `rentingByMe`, `overdueByMe`, `unavailable`.
class MyStateCard extends StatelessWidget {
  const MyStateCard({
    super.key,
    required this.status,
    required this.availableCount,
    required this.total,
    this.umbrellaId,
    this.rentedAt,
    this.dueAt,
    this.onBorrow,
    this.onReturn,
    this.onReport,
    this.locked = true,
    this.onLockChanged,
  });

  final UmbrellaStatus status;
  final int availableCount;
  final int total;

  /// 내가 대여 중인 우산 번호
  final int? umbrellaId;

  /// 대여 시작 시각, 반납 기한 (대여·연체 중일 때 기간 줄에 쓴다)
  final DateTime? rentedAt;
  final DateTime? dueAt;

  /// "우산 대여하기"를 눌렀을 때 (우산 목록으로 이동)
  final VoidCallback? onBorrow;
  final VoidCallback? onReturn;

  /// 분실 신고 버튼을 눌렀을 때. null이면 버튼을 숨긴다.
  final VoidCallback? onReport;

  /// 대여 중인 우산이 잠겨 있는지
  final bool locked;

  /// 잠금요청(true) · 잠금해제(false)를 눌렀을 때
  final ValueChanged<bool>? onLockChanged;

  static final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  /// 대여·연체 중이고 서버가 기간을 알려주면 대여 시작·반납 기한·남은 기간(연체 시간),
  /// 아니면 대여 가능 우산 수와 전체 우산 수를 보여준다.
  List<Widget> _rows() {
    final renting =
        status == UmbrellaStatus.rentingByMe ||
        status == UmbrellaStatus.overdueByMe;
    final start = rentedAt;
    final due = dueAt;
    if (!renting || start == null || due == null) {
      return [
        _InfoRow(label: '대여 가능 우산', value: '$availableCount개'),
        _InfoRow(label: '전체 우산', value: '$total개'),
      ];
    }

    final overdue = status == UmbrellaStatus.overdueByMe;
    final now = DateTime.now();
    final Duration gap = overdue ? now.difference(due) : due.difference(now);
    final hours = gap.inHours.clamp(0, 1 << 30);
    final remaining = gap.isNegative
        ? '0일 0:00'
        : '${gap.inDays}일 ${gap.inHours % 24}:'
              '${'${gap.inMinutes % 60}'.padLeft(2, '0')}';

    return [
      _InfoRow(label: '대여 시작', value: _dateFormat.format(start)),
      _InfoRow(
        label: '반납 기한',
        value: _dateFormat.format(due),
        valueColor: overdue ? AppColors.danger : null,
      ),
      _InfoRow(
        label: overdue ? '연체 시간' : '남은 기간',
        value: overdue ? '+$hours시간' : remaining,
        valueColor: overdue ? AppColors.danger : AppColors.success,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final name = '우산 #${NumberFormat('00').format(umbrellaId ?? 0)}';
    final (title, description) = switch (status) {
      UmbrellaStatus.rentingByMe => (
        '$name 대여 중',
        '남은 대여 기간에 맞춰 제시간에 반납해 주세요.',
      ),
      UmbrellaStatus.overdueByMe => ('$name 연체 중', '연체 기간에 따라 패널티가 부과될 예정이에요.'),
      UmbrellaStatus.ready => ('우산 대여가 가능해요!', '대여하면 반납까지 남은 기간을 알려드릴게요.'),
      _ => ('대여 가능한 우산이 없어요', '지금은 우산을 대여할 수 없어요.'),
    };

    return SectionCard(
      padding: .symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s20),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '현재 상태',
                  style: AppTextStyle.body.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              UmbrellaStatusChip.fromStatus(status),
              if (onReport != null) ...[
                AppSpacing.s8.gapW,
                _ReportButton(onPressed: onReport!),
              ],
            ],
          ),
          AppSpacing.s16.gapH,
          Row(
            spacing: AppSpacing.s12,
            children: [
              UmbrellaStatusIcon.fromStatus(
                status,
                size: AppSize.s24,
                pad: AppSpacing.s10,
                radius: AppRadius.r14,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(title, style: AppTextStyle.headline),
                    Text(
                      description,
                      style: AppTextStyle.micro.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.s12.gapH,
          ..._rows(),
          AppSpacing.s12.gapH,
          switch (status) {
            UmbrellaStatus.rentingByMe => Row(
              spacing: AppSpacing.s8,
              children: [
                Expanded(
                  child: PrimaryButton.large(
                    label: locked ? '잠금해제' : '잠금요청',
                    background: locked ? AppColors.primary : AppColors.subL_2,
                    onPressed: onLockChanged == null
                        ? null
                        : () => onLockChanged!(!locked),
                  ),
                ),
                Expanded(
                  child: PrimaryButton.large(
                    label: '반납하기',
                    background: AppColors.g_2,
                    onPressed: onReturn,
                  ),
                ),
              ],
            ),
            UmbrellaStatus.overdueByMe => PrimaryButton.large(
              label: '반납하기',
              background: AppColors.r_2,
              onPressed: onReturn,
            ),
            UmbrellaStatus.ready => PrimaryButton.large(
              label: '우산 대여하기',
              onPressed: onBorrow,
            ),
            _ => const PrimaryButton.large(label: '우산 대여하기', onPressed: null),
          },
        ],
      ),
    );
  }
}

/// 상태 칩 오른쪽 끝의 원형 분실 신고 버튼
class _ReportButton extends StatelessWidget {
  const _ReportButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '분실 신고',
      child: Container(
        width: AppSize.s30,
        height: AppSize.s30,
        decoration: BoxDecoration(
          shape: .circle,
          color: AppColors.white,
          border: .all(color: AppColors.subL_3),
          boxShadow: const [AppShadow.button],
        ),
        child: AppBaseButton(
          onPressed: onPressed,
          radius: 99,
          child: Center(
            child: AppIcon.alertOutline.icon(size: 13, color: AppColors.subD_2),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.subL_4)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyle.micro.copyWith(color: AppColors.textMuted),
            ),
          ),
          Text(
            value,
            style: AppTextStyle.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
