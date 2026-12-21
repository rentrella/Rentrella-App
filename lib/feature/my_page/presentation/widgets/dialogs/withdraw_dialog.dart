import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/buttons/sub_elevated_button.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/dialog/app_dialog.dart';

/// 회원 탈퇴 확인 다이얼로그
class WithdrawDialog extends StatelessWidget {
  const WithdrawDialog({super.key, this.onWithdraw});

  final VoidCallback? onWithdraw;

  static Future<void> show(BuildContext context, {VoidCallback? onWithdraw}) =>
      AppDialog.show(context, WithdrawDialog(onWithdraw: onWithdraw));

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: Text('회원 탈퇴 하기', style: AppTextStyle.title1),
      children: [
        Text(
          '탈퇴하면 계정 정보가 삭제되고 되돌릴 수 없어요. 정말 탈퇴하시겠어요?',
          style: AppTextStyle.body4.copyWith(color: AppColors.subD_2),
        ),
        Row(
          spacing: AppSpacing.s10,
          children: [
            Expanded(
              child: SubElevatedButton(
                label: '돌아가기',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SubmitButton.small(
                color: AppColors.danger,
                title: '탈퇴',
                onPressed: () {
                  Navigator.of(context).pop();
                  onWithdraw?.call();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
