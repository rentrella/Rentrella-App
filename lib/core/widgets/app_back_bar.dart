import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';

/// 뒤로 가기 + 제목 상단 바 (회원가입, 비밀번호 재설정, 마이페이지, 알림, 문의하기)
class AppBackBar extends StatelessWidget {
  const AppBackBar({
    super.key,
    this.title,
    this.onBack,
    this.trailing,
    this.emphasis = true,
  });

  final String? title;

  /// 지정하지 않으면 이전 화면으로 돌아간다.
  final VoidCallback? onBack;
  final Widget? trailing;

  /// false면 그림자를 숨긴다. (바로 아래에 탭 등이 이어질 때)
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.r,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: emphasis ? const [AppShadow.appBar] : null,
      ),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          IconButton(
            tooltip: '뒤로 가기',
            onPressed:
                onBack ??
                () {
                  if (context.canPop()) context.pop();
                },
            icon: AppIcon.arrowBack.icon(size: AppSize.s22),
          ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.section,
                  ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
