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
  const SubmitButton({super.key, required this.title, required this.onPressed});

  final String title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enable = onPressed != null;
    final radius = BorderRadius.circular(AppRadius.r12);

    return Container(
      decoration: enable
          ? BoxDecoration(
              borderRadius: radius,
              boxShadow: const [AppShadow.submit],
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.actionGradientStart, AppColors.action],
              ),
            )
          : BoxDecoration(borderRadius: radius, color: AppColors.line),
      child: AppBaseButton(
        onPressed: onPressed,
        radius: AppRadius.r12,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s16),
          child: Center(
            child: Text(
              title,
              style: AppTextStyle.headline.copyWith(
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
