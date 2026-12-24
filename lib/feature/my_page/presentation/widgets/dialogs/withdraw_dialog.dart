import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/app_text_field.dart';
import 'package:rentrella/core/widgets/buttons/sub_elevated_button.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/core/widgets/dialog/app_dialog.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';

/// 회원 탈퇴 확인 다이얼로그. 서버가 본인 확인으로 비밀번호를 요구한다.
class WithdrawDialog extends StatefulWidget {
  const WithdrawDialog({super.key, this.onWithdraw});

  final ValueChanged<String>? onWithdraw;

  static Future<void> show(
    BuildContext context, {
    ValueChanged<String>? onWithdraw,
  }) => AppDialog.show(context, WithdrawDialog(onWithdraw: onWithdraw));

  @override
  State<WithdrawDialog> createState() => _WithdrawDialogState();
}

class _WithdrawDialogState extends State<WithdrawDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isEmpty) return;
    final password = _password.text;
    Navigator.of(context).pop();
    widget.onWithdraw?.call(password);
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: Text('회원 탈퇴 하기', style: AppTextStyle.title1),
      children: [
        Text(
          '탈퇴하면 계정 정보가 삭제되고 되돌릴 수 없어요. 본인 확인을 위해 비밀번호를 입력해 주세요.',
          style: AppTextStyle.body4.copyWith(color: AppColors.subD_2),
        ),
        ListenableBuilder(
          listenable: _password,
          builder: (context, _) => AppTextField(
            controller: _password,
            prefixIcon: AppIcon.lock,
            hint: '비밀번호',
            hide: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
        ),
        ListenableBuilder(
          listenable: _password,
          builder: (context, _) => Row(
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
                  onPressed: _password.text.isEmpty ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
