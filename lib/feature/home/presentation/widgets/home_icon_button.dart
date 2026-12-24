import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/base/app_base_button.dart';

class HomeIconButton extends StatelessWidget {
  const HomeIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.iconSize,
    this.showBadge = false,
  });

  final VoidCallback onPressed;
  final AppIcon icon;

  /// 화면 읽기 프로그램이 읽는 이름 (예: 알림)
  final String label;

  /// 아이콘 크기 (기본 16)
  final double? iconSize;

  /// 버튼 오른쪽 위에 빨간 점을 보일지 (예: 확인하지 않은 알림)
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: AppSize.s36,
            width: AppSize.s36,
            decoration: BoxDecoration(
              shape: .circle,
              color: AppColors.white,
              border: .all(color: AppColors.subL_3, width: 1),
              boxShadow: const [AppShadow.button],
            ),
            child: AppBaseButton(
              onPressed: onPressed,
              radius: 99,
              child: Center(
                child: icon.icon(
                  size: iconSize ?? AppSize.s16,
                  color: AppColors.subD_2,
                ),
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              top: 1,
              right: 1,
              child: IgnorePointer(
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
