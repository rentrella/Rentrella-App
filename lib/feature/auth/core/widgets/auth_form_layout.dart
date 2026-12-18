import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/app_banner.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';

/// 인증 화면 공통 레이아웃
///
/// 상단 바 + (단계 · 제목 · 부제목 · 폼) 스크롤 영역 + 하단 제출 버튼과 안내 링크로 구성된다.
/// 입력 오류는 각 칸 아래에 보여주고, 서버 오류는 각 화면에서 `AppToast`로 알린다.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    this.appBar = const AppBanner(),
    this.step,
    required this.title,
    this.subtitle,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.footerText,
    this.footerAction,
    this.onFooterAction,
  });

  /// 상단 바. 기본은 로고 바, 뒤로 가기가 필요하면 `AppBackBar`를 넘긴다.
  final Widget appBar;

  /// 제목 위 단계 표시 (예: "1 / 2 · 이메일 인증")
  final String? step;
  final String title;
  final String? subtitle;

  /// 폼 필드 목록 (간격 22로 배치)
  final List<Widget> fields;

  final String submitLabel;

  /// null이면 제출 버튼이 비활성으로 보인다.
  final VoidCallback? onSubmit;

  /// 하단 안내 문구와 링크 (예: "처음 오셨나요?" / "회원가입")
  final String? footerText;
  final String? footerAction;
  final VoidCallback? onFooterAction;

  /// 서버 오류 메시지. null이면 숨김

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: AppColors.white,
      appBar: appBar,
      // 키보드가 올라오면 화면이 줄어들고, 제출 버튼도 내용과 함께 스크롤된다.
      resizeForKeyboard: true,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Padding(
                  padding: .symmetric(
                    vertical: AppSpacing.s28,
                    horizontal: AppSpacing.s20,
                  ),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: AppSpacing.s22,
                    children: [
                      Column(
                        crossAxisAlignment: .start,
                        spacing: AppSpacing.s8,
                        children: [
                          if (step != null)
                            Text(
                              step!,
                              style: AppTextStyle.label.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          Text(title, style: AppTextStyle.screenTitle),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: AppTextStyle.body.copyWith(
                                color: AppColors.textSub,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                      ...fields,
                    ],
                  ),
                ),
                const Spacer(),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [AppShadow.bottomBar],
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.s20,
                      AppSpacing.s12,
                      AppSpacing.s20,
                      AppSpacing.s28,
                    ),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: AppSpacing.s8,
                      children: [
                        SubmitButton(onPressed: onSubmit, title: submitLabel),
                        if (footerText != null && footerAction != null)
                          AuthFooterLink(
                            text: footerText!,
                            action: footerAction!,
                            onPressed: onFooterAction,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 하단 안내 한 줄 (회색 문구 + 파란 링크)
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.text,
    required this.action,
    required this.onPressed,
  });

  final String text;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.label.copyWith(
      color: AppColors.textMuted,
      fontWeight: FontWeight.w400,
    );
    return Row(
      mainAxisAlignment: .center,
      children: [
        Text(text, style: style),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.action,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.s6,
              vertical: AppSpacing.s8,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.padded,
            textStyle: style.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(action),
        ),
      ],
    );
  }
}
