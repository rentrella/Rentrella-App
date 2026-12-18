import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';

/// 확정 디자인 입력칸 (높이 52 · 모서리 12 · 글자 16)
///
/// 칸 아래에는 [error] → [success] → [helper] 순으로 한 줄만 보여준다.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.controller,
    this.onChanged,
    this.prefixIcon,
    this.hint,
    this.focusNode,
    this.error,
    this.success,
    this.helper,
    this.suffix,
    this.suffixText,
    this.hide,
    this.hideChar,
    this.action,
    this.textInputAction,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.enabled = true,
  });

  final String? label;
  final AppIcon? prefixIcon;

  /// 칸 안쪽 오른쪽 위젯 (비밀번호 보기 버튼, 남은 시간 등)
  final Widget? suffix;

  /// 칸 안쪽 오른쪽 고정 글자 (예: `@gsm.hs.kr`)
  final String? suffixText;
  final String? hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  /// 오류 문구. null이 아니면 빨간 테두리와 경고 아이콘이 붙는다.
  final String? error;

  /// 성공 문구 (예: "사용할 수 있는 이메일이에요."). 초록 체크와 함께 보인다.
  final String? success;

  /// 도움말 문구 (회색)
  final String? helper;
  final bool? hide;
  final String? hideChar;

  /// 칸 바깥 오른쪽 버튼 (예: "재발송")
  final Widget? action;

  /// 키보드 엔터 동작. `next`면 다음 입력칸으로 이동한다.
  final TextInputAction? textInputAction;

  /// 엔터(`done` 등) 입력 시 콜백 (예: 폼 제출)
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  BoxDecoration _buildDecoration() {
    final borderColor = widget.error != null
        ? AppColors.danger
        : _focusNode.hasFocus
        ? AppColors.action
        : AppColors.subL_3;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.r12),
      color: AppColors.white,
      border: .all(color: borderColor, width: 1.5),
      boxShadow: const [AppShadow.input],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        if (widget.label != null)
          Text(widget.label!, style: AppTextStyle.label),
        SizedBox(
          height: AppSize.s52,
          child: Row(
            crossAxisAlignment: .stretch,
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _focusNode.requestFocus,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: _buildDecoration(),
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.s14),
                    child: Row(
                      spacing: AppSpacing.s10,
                      children: [
                        if (widget.prefixIcon != null)
                          widget.prefixIcon!.icon(size: AppSize.s20),
                        Expanded(
                          child: TextField(
                            focusNode: _focusNode,
                            // 키보드가 올라올 때 칸 아래의 안내 문구와 하단 버튼까지 보이게 스크롤한다.
                            scrollPadding: EdgeInsets.fromLTRB(
                              AppSpacing.s20,
                              AppSpacing.s20,
                              AppSpacing.s20,
                              140.h,
                            ),
                            enabled: widget.enabled,
                            obscureText: widget.hide ?? false,
                            obscuringCharacter: widget.hideChar ?? '•',
                            style: AppTextStyle.input,
                            controller: widget.controller,
                            onChanged: widget.onChanged,
                            textInputAction: widget.textInputAction,
                            onSubmitted: widget.onSubmitted,
                            keyboardType: widget.keyboardType,
                            inputFormatters: widget.inputFormatters,
                            maxLength: widget.maxLength,
                            cursorColor: AppColors.action,
                            decoration: InputDecoration(
                              isDense: true,
                              counterText: '',
                              contentPadding: .zero,
                              border: InputBorder.none,
                              hintText: widget.hint,
                              hintStyle: AppTextStyle.input.copyWith(
                                color: AppColors.subL_1,
                              ),
                            ),
                          ),
                        ),
                        if (widget.suffixText != null)
                          Text(
                            widget.suffixText!,
                            style: AppTextStyle.input.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        // 엔터(next) 이동 시 버튼을 건너뛰고 다음 입력칸으로 간다.
                        if (widget.suffix != null)
                          ExcludeFocusTraversal(child: widget.suffix!),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.action != null)
                ExcludeFocusTraversal(child: widget.action!),
            ],
          ),
        ),
        ?_buildMessage(),
      ],
    );
  }

  Widget? _buildMessage() {
    if (widget.error != null) {
      return AppFieldMessage.error(widget.error!);
    }
    if (widget.success != null) {
      return AppFieldMessage.success(widget.success!);
    }
    if (widget.helper != null) {
      return AppFieldMessage.helper(widget.helper!);
    }
    return null;
  }
}

/// 입력칸 아래 한 줄 안내 (오류 · 성공 · 도움말)
class AppFieldMessage extends StatelessWidget {
  const AppFieldMessage.error(this.message, {super.key})
    : color = AppColors.danger,
      icon = AppIcon.alertOutline,
      prefix = null;

  const AppFieldMessage.success(this.message, {super.key})
    : color = AppColors.success,
      icon = null,
      prefix = '✓ ';

  const AppFieldMessage.helper(this.message, {super.key})
    : color = AppColors.textMuted,
      icon = null,
      prefix = null;

  final String message;
  final Color color;
  final AppIcon? icon;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      '${prefix ?? ''}$message',
      style: AppTextStyle.caption.copyWith(color: color),
    );
    if (icon == null) return text;
    return Row(
      crossAxisAlignment: .start,
      spacing: AppSpacing.s6,
      children: [
        Padding(
          padding: EdgeInsets.only(top: AppSpacing.s2),
          child: icon!.icon(size: AppSize.s14, color: color),
        ),
        Expanded(child: text),
      ],
    );
  }
}
