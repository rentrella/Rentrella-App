import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';

/// 상태 라벨 칩. 우산 상태 · 알림 상태 등에 사용
///
/// 기본은 12/600(상태 카드·배너), [small]은 10/600(우산 카드·알림 카드)
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.background,
    required this.color,
    this.small = false,
  });

  final String label;
  final Color background;
  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final base = small ? AppTextStyle.content3 : AppTextStyle.micro;
    return Container(
      decoration: BoxDecoration(
        borderRadius: .circular(AppRadius.r18),
        color: background,
      ),
      padding: small
          ? .symmetric(horizontal: 7, vertical: AppSpacing.s2)
          : .symmetric(horizontal: AppSpacing.s8, vertical: AppSpacing.s4),
      child: Text(
        label,
        maxLines: 1,
        style: base.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
