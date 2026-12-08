import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';

/// 화면 하단 주요 제출 버튼 (17/700 · 모서리 12 · 세로 패딩 16)
///
/// `onPressed`가 null이면 회색 비활성 상태가 된다.
class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, required this.title, required this.onPressed})
    : _small = false,
      color = null;

  /// 다이얼로그용 작은 버튼 (12/700 · 모서리 8 · 세로 패딩 10)
  ///
  /// [color]를 주면 그라데이션 대신 단색으로 칠한다. (예: 로그아웃의 빨강)
  const SubmitButton.small({
    super.key,
    required this.title,
    required this.onPressed,
    this.color,
  }) : _small = true;

  final String title;
  final VoidCallback? onPressed;
  final Color? color;
  final bool _small;

  @override
  Widget build(BuildContext context) {
    final enable = onPressed != null;
    final r = _small ? AppRadius.r8 : AppRadius.r12;
    final radius = BorderRadius.circular(r);

    return Container(
      decoration: enable
          ? BoxDecoration(
              borderRadius: radius,
              boxShadow: [_small ? AppShadow.button : AppShadow.submit],
              color: color,
              gradient: color != null
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.actionGradientStart, AppColors.action],
                    ),
            )
          : BoxDecoration(borderRadius: radius, color: AppColors.line),
      child: AppBaseButton(
        onPressed: onPressed,
        radius: r,
        child: Padding(
          padding: _small
              ? .symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10)
              : .all(AppSpacing.s16),
          child: Center(
            child: Text(
              title,
              style: (_small ? AppTextStyle.button2 : AppTextStyle.headline)
                  .copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: enable ? AppColors.white : AppColors.disabledText,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
