import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/feature/auth/core/enum/security_level.dart';

/// 비밀번호 입력칸 바로 아래에 붙는 강도 막대 3칸 + 안내 한 줄
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final level = SecurityLevel.of(password);
    final color = switch (level) {
      null => AppColors.line,
      SecurityLevel.low => AppColors.danger,
      SecurityLevel.middle => AppColors.o_2,
      SecurityLevel.high => AppColors.success,
    };
    final filled = level == null ? 0 : level.index + 1;

    return Column(
      crossAxisAlignment: .start,
      spacing: AppSpacing.s6,
      children: [
        Row(
          spacing: AppSpacing.s4,
          children: [
            for (var i = 0; i < SecurityLevel.values.length; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: AppSize.s4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: i < filled ? color : AppColors.line,
                  ),
                ),
              ),
          ],
        ),
        Text.rich(
          TextSpan(
            style: AppTextStyle.caption.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w400,
            ),
            children: [
              if (level != null)
                TextSpan(
                  text: '${level.label}  ',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              TextSpan(text: SecurityLevel.hintFor(password)),
            ],
          ),
        ),
      ],
    );
  }
}
