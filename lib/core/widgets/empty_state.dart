import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';

/// 목록이 비었을 때 가운데에 두는 안내 — 연파랑 원 아이콘, 제목, 설명
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final AppIcon icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        spacing: AppSpacing.s10,
        children: [
          Container(
            padding: .all(AppSpacing.s16),
            decoration: const BoxDecoration(
              shape: .circle,
              color: AppColors.chipBlue,
            ),
            child: icon.icon(size: 28.r),
          ),
          Text(
            title,
            style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            description,
            textAlign: .center,
            style: AppTextStyle.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
