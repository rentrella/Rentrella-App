import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/buttons/sub_elevated_button.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/dialog/app_dialog.dart';

/// 우산 대여 확인 다이얼로그
class BorrowDialog extends StatelessWidget {
  const BorrowDialog({super.key, required this.umbrella, this.onBorrow});

  /// 우산 이름 (예: 우산 #01)
  final String umbrella;
  final VoidCallback? onBorrow;

  static Future<void> show(
    BuildContext context, {
    required String umbrella,
    VoidCallback? onBorrow,
  }) => AppDialog.show(
    context,
    BorrowDialog(umbrella: umbrella, onBorrow: onBorrow),
  );

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: Text('우산 대여하기', style: AppTextStyle.title1),
      children: [
        Column(
          crossAxisAlignment: .start,
          spacing: AppSpacing.s4,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: umbrella,
                    style: AppTextStyle.title3.copyWith(
                      fontSize: AppTextStyle.title3.fontSize! * 0.9,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                  const TextSpan(text: ' 를 대여하시겠어요?'),
                ],
              ),
              style: AppTextStyle.micro.copyWith(
                color: AppColors.textSub,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              '분실 시 변상 책임이 있습니다.',
              style: AppTextStyle.micro.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        Row(
          spacing: AppSpacing.s10,
          children: [
            Expanded(
              child: SubElevatedButton(
                label: '취소',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SubmitButton.small(
                title: '대여하기',
                onPressed: () {
                  Navigator.of(context).pop();
                  onBorrow?.call();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
