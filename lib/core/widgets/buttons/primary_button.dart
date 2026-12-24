import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';

/// 단색 버튼. 우산 카드(기본)와 상태 카드([PrimaryButton.large])에서 쓴다.
///
/// `onPressed`가 null이면 회색 비활성 상태가 된다.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.background = AppColors.primary,
    this.foreground = AppColors.white,
    this.loading = false,
    this.labelSize,
  }) : _large = false;

  /// 상태 카드용 큰 버튼 (14/700 · 모서리 12 · 세로 패딩 13)
  const PrimaryButton.large({
    super.key,
    required this.onPressed,
    required this.label,
    this.background = AppColors.primary,
    this.foreground = AppColors.white,
    this.loading = false,
    this.labelSize,
  }) : _large = true;

  final String label;
  final VoidCallback? onPressed;

  final Color? background;
  final Color foreground;
  final bool _large;

  /// true면 라벨 왼쪽에 작은 로딩 표시를 붙인다. 보통 [onPressed]는 null로 함께 쓴다.
  final bool loading;

  /// 라벨 글자 크기. 좁은 자리에서 한 줄에 담으려고 줄일 때 쓴다.
  final double? labelSize;

  @override
  Widget build(BuildContext context) {
    final bool enable = onPressed != null;
    final radius = _large ? AppRadius.r12 : AppRadius.r8;
    final style = (_large ? AppTextStyle.label : AppTextStyle.button2).copyWith(
      fontWeight: FontWeight.w700,
      height: 1.2,
    );

    return Container(
      decoration: BoxDecoration(
        color: enable ? background : AppColors.subL_3,
        borderRadius: .circular(radius),
        boxShadow: enable || _large ? const [AppShadow.button] : null,
      ),
      child: AppBaseButton(
        onPressed: onPressed,
        radius: radius,
        child: Padding(
          padding: .symmetric(
            vertical: _large ? 13 : AppSpacing.s8,
            horizontal: AppSpacing.s12,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s6,
              children: [
                if (loading)
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: enable ? foreground : AppColors.subL_2,
                    ),
                  ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(
                      fontSize: labelSize,
                      color: enable ? foreground : AppColors.subL_2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
