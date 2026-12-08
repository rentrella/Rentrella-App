import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/inputs/app_check_box.dart';
import 'package:rentrella/feature/auth/signup/signup_term.dart';

/// 약관 동의 카드 — "약관 전체 동의" + 항목별 체크와 "보기" 링크
class TermsAgreementCard extends StatelessWidget {
  const TermsAgreementCard({
    super.key,
    required this.agreedTerms,
    required this.allAgreed,
    required this.onAllToggled,
    required this.onToggled,
    required this.onView,
  });

  final Set<SignupTerm> agreedTerms;
  final bool allAgreed;
  final VoidCallback onAllToggled;
  final ValueChanged<SignupTerm> onToggled;

  /// "보기"를 눌러 약관 내용을 열 때
  final ValueChanged<SignupTerm> onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(AppRadius.r16),
        border: .all(color: AppColors.subL_3),
      ),
      padding: .symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: .symmetric(vertical: AppSpacing.s4),
            child: AppCheckBoxTile(
              checked: allAgreed,
              label: '약관 전체 동의',
              bold: true,
              trailing: const SizedBox.shrink(),
              onChanged: (_) => onAllToggled(),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.subL_3),
          for (final (index, term) in SignupTerm.values.indexed) ...[
            if (index > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.subL_4),
            Padding(
              padding: .symmetric(vertical: AppSpacing.s6),
              child: AppCheckBoxTile(
                checked: agreedTerms.contains(term),
                label: term.label,
                onChanged: (_) => onToggled(term),
                trailing: TextButton(
                  onPressed: () => onView(term),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    padding: .symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s8,
                    ),
                    minimumSize: Size.zero,
                    textStyle: AppTextStyle.label.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: Text('보기', semanticsLabel: '${term.title} 보기'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
