import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';

/// 22px 체크 표시 (모서리 6). 누르는 동작은 감싸는 쪽([AppCheckBoxTile])에서 처리한다.
class AppCheckMark extends StatelessWidget {
  const AppCheckMark({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: AppSize.s22,
      height: AppSize.s22,
      decoration: BoxDecoration(
        color: checked ? AppColors.action : AppColors.white,
        borderRadius: .circular(AppRadius.r6),
        border: .all(
          color: checked ? AppColors.action : AppColors.checkBorder,
          width: 1.5,
        ),
      ),
      child: checked
          ? Icon(Icons.check_rounded, size: AppSize.s16, color: AppColors.white)
          : null,
    );
  }
}

/// 체크 표시 + 라벨 한 줄. 줄 전체가 눌린다. (로그인 유지, 약관 동의)
class AppCheckBoxTile extends StatelessWidget {
  const AppCheckBoxTile({
    super.key,
    required this.checked,
    required this.label,
    required this.onChanged,
    this.bold = false,
    this.trailing,
  });

  final bool checked;
  final String label;
  final ValueChanged<bool> onChanged;

  /// "약관 전체 동의"처럼 강조하는 줄 (16/700)
  final bool bold;

  /// 라벨 오른쪽 위젯 (예: "보기" 링크)
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? AppTextStyle.body.copyWith(
            fontSize: AppTextStyle.input.fontSize,
            fontWeight: FontWeight.w700,
            height: 1.3,
          )
        : AppTextStyle.body.copyWith(height: 1.3);

    return Row(
      spacing: AppSpacing.s8,
      children: [
        Flexible(
          fit: trailing == null ? FlexFit.loose : FlexFit.tight,
          child: Semantics(
            checked: checked,
            label: label,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: .circular(AppRadius.r8),
              onTap: () => onChanged(!checked),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.s4),
                child: Row(
                  mainAxisSize: trailing == null ? .min : .max,
                  spacing: AppSpacing.s10,
                  children: [
                    AppCheckMark(checked: checked),
                    Flexible(child: Text(label, style: style)),
                  ],
                ),
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
