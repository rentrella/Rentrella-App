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
      // 버튼 기본 여백 때문에 아이콘이 안쪽으로 밀리지 않도록 크기를 줄이고,
      // 왼쪽 아이콘과 대칭이 되게 칸 가장자리에서 14 떨어진 자리에 맞춘다.
      suffix: Transform.translate(
        offset: const Offset(4, 0),
        child: IconButton(
          tooltip: _hide ? '비밀번호 보기' : '비밀번호 숨기기',
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => setState(() => _hide = !_hide),
          icon: (_hide ? AppIcon.visibilityOff : AppIcon.visibility).icon(
            size: AppSize.s20,
          ),
        ),
      ),
    );
  }
}
