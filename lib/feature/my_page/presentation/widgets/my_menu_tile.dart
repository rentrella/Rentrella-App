import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';

/// 마이페이지 메뉴 한 줄 (아이콘 + 이름 + 오른쪽 표시)
class MyMenuTile extends StatelessWidget {
  const MyMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.trailing,
    this.danger = false,
    this.divider = true,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onPressed;

  /// 지정하지 않으면 오른쪽 화살표(›)를 보여준다. 숨기려면 빈 위젯을 넘긴다.
  final Widget? trailing;

  /// 로그아웃처럼 빨간색으로 표시
  final bool danger;

  /// 아래 구분선
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.text;

    return Material(
      color: AppColors.white,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: AppColors.subL_4))
                : null,
          ),
          padding: .symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s16,
          ),
          child: Row(
            spacing: AppSpacing.s14,
            children: [
              icon.icon(size: AppSize.s20, color: color),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyle.label.copyWith(height: 1.2, color: color),
                ),
              ),
              trailing ??
                  AppIcon.arrowForward.icon(
                    size: AppSize.s14,
                    color: AppColors.subL_2,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
