import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';

/// 로고가 있는 상단 바 (로그인, 홈). 높이 60, 로고 너비 128
class AppBanner extends StatelessWidget {
  const AppBanner({super.key, this.suffix, this.emphasis = true});

  /// 오른쪽 위젯 (홈의 아이콘 버튼들)
  final Widget? suffix;

  /// false면 그림자를 숨긴다. (스크롤 시 다른 고정 헤더가 그림자를 가질 때)
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 60.r,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: emphasis ? const [AppShadow.appBar] : null,
      ),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Row(
        children: [
          // 우측 suffix 공간이 부족하면 로고가 줄어들도록 Expanded 처리
          Expanded(
            child: Align(
              alignment: .centerLeft,
              child: Semantics(
                label: 'Rentrella 우산 대여 서비스',
                image: true,
                child: AppIcon.appLogo.icon(width: 128.r),
              ),
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }
}
