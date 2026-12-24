import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/enum/notification_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/utils/date_utils.dart';
import 'package:rentrella/core/widgets/app_chip.dart';
import 'package:rentrella/core/widgets/app_icon_box.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';

/// 알림 한 건. 접힌 상태에서는 제목 줄만 보이고, 누르면 내용이 펼쳐진다.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.model,
    required this.expanded,
    required this.onPressed,
    this.tucked = false,
    this.onOpenTarget,
  });

  /// 다음 카드가 이 카드 아래쪽을 덮는 높이
  static const double overlap = 14;

  /// 다음 카드 밑으로 아래쪽이 깔리는지. 가려지는 만큼 아래 여백을 더 둔다.
  final bool tucked;

  final NotificationModel model;
  final bool expanded;
  final VoidCallback onPressed;

  /// 문의·신고 알림이면 그 내역 화면으로 가는 버튼을 펼친 카드에 보여준다.
  final VoidCallback? onOpenTarget;

  (AppIcon, Color) get _leading => switch (model.status) {
    NotificationStatus.returned => (AppIcon.umbrellaFold, AppColors.primary),
    NotificationStatus.overdue => (AppIcon.umbrellaFlipped, AppColors.r_2),
    NotificationStatus.service => (AppIcon.alertOutline, AppColors.subD_2),
    NotificationStatus.inquiry => (AppIcon.bubbleChat, AppColors.subD_2),
  };

  /// (라벨, 배경색, 글자색)
  (String, Color, Color)? get _label => switch (model.status) {
    NotificationStatus.returned => ('반납 완료', AppColors.g_3, AppColors.g_2),
    NotificationStatus.overdue => ('연체됨', AppColors.r_3, AppColors.r_2),
    NotificationStatus.service || NotificationStatus.inquiry => null,
  };

  @override
  Widget build(BuildContext context) {
    final (icon, iconBackground) = _leading;
    final label = _label;
    final small = AppTextStyle.micro.copyWith(
      fontSize: 11.sp,
      fontWeight: FontWeight.w400,
    );

    return Semantics(
      button: true,
      expanded: expanded,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: .circular(AppRadius.r12),
          border: .all(color: AppColors.cardBorder),
          boxShadow: [
            expanded
                ? const BoxShadow(
                    color: Color(0x291E3C64),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  )
                // 겹쳐 쌓인 카드는 위쪽으로 그림자가 진다.
                : const BoxShadow(
                    color: Color(0x121E3C64),
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              padding: expanded
                  ? EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      18,
                    )
                  : EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s14,
                      AppSpacing.s16,
                      tucked ? AppSpacing.s10 + overlap : AppSpacing.s14,
                    ),
              child: Row(
                // 접힌 카드는 제목 줄을 아이콘 가운데에 맞춘다.
                crossAxisAlignment: expanded ? .start : .center,
                spacing: AppSpacing.s12,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: model.read && !expanded ? 0.6 : 1,
                    child: AppIconBox(
                      icon: icon,
                      background: iconBackground,
                      size: AppSize.s18,
                      pad: 9,
                      radius: AppRadius.r12,
                    ),
                  ),
                  Expanded(
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: AppSpacing.s4,
                        children: [
                          Row(
                            spacing: AppSpacing.s6,
                            children: [
                              Expanded(
                                child: Row(
                                  spacing: AppSpacing.s6,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        model.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        // 읽은 알림은 한 단계 옅게 보여준다.
                                        style: AppTextStyle.label.copyWith(
                                          fontWeight: model.read
                                              ? FontWeight.w600
                                              : FontWeight.w700,
                                          color: model.read && !expanded
                                              ? AppColors.subD_2
                                              : AppColors.text,
                                        ),
                                      ),
                                    ),
                                    if (label != null)
                                      AppChip(
                                        label: label.$1,
                                        background: label.$2,
                                        color: label.$3,
                                        small: true,
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                AppDateUtils.formatRelative(model.date),
                                style: small.copyWith(color: AppColors.subL_1),
                              ),
                              if (!model.read)
                                Semantics(
                                  label: '읽지 않음',
                                  child: Container(
                                    width: AppSize.s8,
                                    height: AppSize.s8,
                                    decoration: const BoxDecoration(
                                      shape: .circle,
                                      color: AppColors.action,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (expanded) ...[
                            Text(
                              model.message,
                              style: AppTextStyle.micro.copyWith(
                                fontWeight: FontWeight.w400,
                                height: 1.6,
                                color: AppColors.subD_2,
                              ),
                            ),
                            if (onOpenTarget != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: onOpenTarget,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      vertical: AppSpacing.s4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    foregroundColor: AppColors.action,
                                  ),
                                  child: Text(
                                    model.target!.report ? '처리 내용 보기' : '답변 보기',
                                    style: AppTextStyle.micro.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.action,
                                    ),
                                  ),
                                ),
                              ),
                            if (model.overdue != null)
                              Text(
                                '+ 연체 ${AppDateUtils.formatDuration(model.overdue!)}',
                                style: small.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.danger,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
