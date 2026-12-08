import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';

/// 마이페이지의 흰 섹션 카드
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(AppRadius.r8),
        boxShadow: AppShadow.sectionApp,
      ),
      padding: padding ?? EdgeInsets.all(AppSpacing.s20),
      child: child,
    );
  }
}
