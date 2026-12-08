import 'package:flutter/material.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/widgets/app_chip.dart';

import '../../theme/color/app_colors.dart';

class UmbrellaStatusChip extends StatelessWidget {
  const UmbrellaStatusChip.fromStatus(
    this.status, {
    super.key,
    this.small = false,
  });

  final UmbrellaStatus status;

  /// 우산 카드처럼 좁은 곳에서 쓰는 작은 칩
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (label, background, color) = switch (status) {
      UmbrellaStatus.ready => ('준비됨', AppColors.pL_4, AppColors.action),
      UmbrellaStatus.rentingByMe => ('대여중', AppColors.g_3, AppColors.g_2),
      UmbrellaStatus.overdueByMe => ('연체됨', AppColors.r_3, AppColors.r_2),
      UmbrellaStatus.overdue ||
      UmbrellaStatus.rented ||
      UmbrellaStatus.unavailable ||
      UmbrellaStatus.broken => ('대여불가', AppColors.subL_3, AppColors.subD_4),
    };
    return AppChip(
      label: label,
      background: background,
      color: color,
      small: small,
    );
  }
}
