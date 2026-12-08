import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/feature/auth/signup/signup_term.dart';

/// 약관 내용 바텀시트. "동의하고 닫기"를 누르면 true를 돌려준다.
class TermsSheet extends StatelessWidget {
  const TermsSheet({super.key, required this.term});

  final SignupTerm term;

  static Future<bool?> show(BuildContext context, SignupTerm term) =>
      showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: AppColors.scrim,
        builder: (_) => TermsSheet(term: term),
      );

  @override
  Widget build(BuildContext context) {
    final sections = term.sections;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .vertical(top: .circular(AppRadius.r24)),
      ),
      padding: EdgeInsets.only(top: AppSpacing.s12),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Center(
            child: Container(
              width: 40.r,
              height: 4.r,
              decoration: BoxDecoration(
                color: AppColors.subL_3,
                borderRadius: .circular(99),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s16,
              AppSpacing.s20,
              AppSpacing.s16,
            ),
            child: Text(
              term.title,
              style: AppTextStyle.title2.copyWith(height: 1.3),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 380.r),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s20,
                0,
                AppSpacing.s20,
                AppSpacing.s24,
              ),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  for (final (index, (title, content)) in sections.indexed) ...[
                    if (index > 0)
                      Divider(
                        height: AppSpacing.s32,
                        thickness: 1,
                        color: AppColors.subL_4,
                      ),
                    Text(
                      title,
                      style: AppTextStyle.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: AppSpacing.s6),
                    Text(
                      content,
                      style: AppTextStyle.label.copyWith(
                        color: AppColors.textSub,
                        fontWeight: FontWeight.w400,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.subL_4)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F1E3C64),
                  blurRadius: 14,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s14,
              AppSpacing.s20,
              AppSpacing.s28,
            ),
            child: SubmitButton(
              title: '동의하고 닫기',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
  }
}
