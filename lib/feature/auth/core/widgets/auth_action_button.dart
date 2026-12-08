import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';

/// 입력칸 바깥 오른쪽 버튼 (인증번호 받기 · 다시 받기). `onPressed`가 null이면 비활성
class AuthActionButton extends StatelessWidget {
  const AuthActionButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  final String title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enable = onPressed != null;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.r12),
        color: enable ? AppColors.subL_4 : AppColors.line,
      ),
      child: AppBaseButton(
        radius: AppRadius.r12,
        splashColor: AppColors.subL_3,
        onPressed: onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Center(
            widthFactor: 1,
            child: Text(
              title,
              style: AppTextStyle.body.copyWith(
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: enable ? AppColors.action : AppColors.disabledText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
