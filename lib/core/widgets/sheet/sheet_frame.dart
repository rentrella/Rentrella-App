import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';

/// 바텀시트 틀 — 손잡이, 제목, 안내 문구 아래에 [children]을 쌓는다.
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // 키보드가 올라오면 시트가 그 위로 밀려 올라간다.
      padding: .only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: .vertical(top: Radius.circular(24.r)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E4A6FA5),
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          padding: .fromLTRB(
            AppSpacing.s20,
            AppSpacing.s12,
            AppSpacing.s20,
            AppSpacing.s28,
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            spacing: AppSpacing.s16,
            children: [
              Center(
                child: Container(
                  width: 40.r,
                  height: 4.r,
                  decoration: BoxDecoration(
                    color: AppColors.subL_3,
                    borderRadius: .circular(2),
                  ),
                ),
              ),
              Semantics(
                header: true,
                child: Text(title, style: AppTextStyle.section),
              ),
              Text(
                description,
                style: AppTextStyle.caption.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: AppColors.textMuted,
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
