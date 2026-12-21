import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';

/// 상태 칩 오른쪽 끝의 원형 분실 신고 버튼 (홈 상단, 마이페이지)
class ReportButton extends StatelessWidget {
  const ReportButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '분실 신고',
      child: Container(
        width: AppSize.s24,
        height: AppSize.s24,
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
            child: AppIcon.warningTriangle.icon(
              size: 13,
              color: AppColors.danger,
            ),
          ),
        ),
      ),
    );
  }
}
