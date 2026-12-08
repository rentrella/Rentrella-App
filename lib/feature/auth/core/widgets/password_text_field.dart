import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/widgets/app_text_field.dart';

/// 보기/숨기기 토글이 포함된 비밀번호 입력 필드
class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.onChanged,
    this.error,
    this.success,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? error;
  final String? success;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      prefixIcon: AppIcon.lock,
      controller: widget.controller,
      onChanged: widget.onChanged,
      error: widget.error,
      success: widget.success,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      hide: _hide,
      suffix: IconButton(
        tooltip: _hide ? '비밀번호 보기' : '비밀번호 숨기기',
        visualDensity: VisualDensity.compact,
        onPressed: () => setState(() => _hide = !_hide),
        icon: (_hide ? AppIcon.visibilityOff : AppIcon.visibility).icon(
          size: AppSize.s20,
        ),
      ),
    );
  }
}
