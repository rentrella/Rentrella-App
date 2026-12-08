import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/app_text_field.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/feature/auth/core/auth_validators.dart';
import 'package:rentrella/feature/auth/core/widgets/auth_action_button.dart';
import 'package:rentrella/feature/auth/core/widgets/auth_form_layout.dart';
import 'package:rentrella/feature/auth/core/widgets/password_strength_bar.dart';
import 'package:rentrella/feature/auth/core/widgets/password_text_field.dart';
import 'package:rentrella/feature/auth/signup/bloc/signup_bloc.dart';
import 'package:rentrella/feature/auth/signup/presentation/widgets/terms_agreement_card.dart';
import 'package:rentrella/feature/auth/signup/presentation/widgets/terms_sheet.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignupBloc(authRepository: context.read()),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatelessWidget {
  const _SignupView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SignupBloc>();
    void toLogin() => context.goNamed(AppRoutes.login.name);

    return BlocConsumer<SignupBloc, SignupState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.bannerError != curr.bannerError,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          AppToast.show(context, '회원가입이 완료됐어요.', type: AppToastType.success);
          toLogin();
        } else if (state.bannerError != null) {
          // 서버 오류와 약관 미동의는 토스트로 알린다.
          AppToast.show(context, state.bannerError!, type: AppToastType.error);
        }
      },
      builder: (context, state) {
        final passwordsMatch =
            state.passwordConfirm.isNotEmpty &&
            state.password == state.passwordConfirm;

        return AuthFormLayout(
          appBar: AppBackBar(onBack: toLogin),
          title: '회원가입',
          subtitle: '학교 이메일로 1분이면 가입할 수 있어요.',
          submitLabel: '가입하기',
          onSubmit: state.canSubmit
              ? () => bloc.add(const SignupSubmitted())
              : null,
          footerText: '이미 계정이 있나요?',
          footerAction: '로그인',
          onFooterAction: toLogin,
          fields: [
            AppTextField(
              label: '이름',
              hint: '이름을 입력해 주세요',
              prefixIcon: AppIcon.personOutline,
              onChanged: (v) => bloc.add(SignupNameChanged(v)),
              textInputAction: TextInputAction.next,
              error: state.nameError,
            ),
            AppTextField(
              label: '학교 이메일',
              hint: '이메일을 입력해 주세요',
              prefixIcon: AppIcon.email,
              suffixText: '@${AppPolicy.emailDomain}',
              keyboardType: TextInputType.emailAddress,
              inputFormatters: AuthValidators.emailIdFormatters,
              onChanged: (v) =>
                  bloc.add(SignupEmailChanged(AuthValidators.withDomain(v))),
              textInputAction: TextInputAction.next,
              error: state.emailError,
              success: state.codeSent ? '인증번호를 보냈어요. 메일을 확인해 주세요.' : null,
            ),
            AppTextField(
              action: AuthActionButton(
                title: state.codeSent ? '다시 받기' : '인증번호 받기',
                onPressed: state.email.isEmpty
                    ? null
                    : () => bloc.add(const SignupCodeRequested()),
              ),
              label: '인증번호',
              hint: '6자리 입력',
              prefixIcon: AppIcon.key,
              keyboardType: TextInputType.number,
              inputFormatters: AuthValidators.codeFormatters,
              onChanged: (v) => bloc.add(SignupCodeChanged(v)),
              textInputAction: TextInputAction.next,
              error: state.codeError,
            ),
            Column(
              crossAxisAlignment: .stretch,
              spacing: AppSpacing.s18,
              children: [
                PasswordTextField(
                  label: '비밀번호',
                  hint:
                      '${AppPolicy.passwordMinLength}~'
                      '${AppPolicy.passwordMaxLength}자로 입력해 주세요',
                  onChanged: (v) => bloc.add(SignupPasswordChanged(v)),
                  textInputAction: TextInputAction.next,
                  error: state.passwordError,
                ),
                PasswordStrengthBar(password: state.password),
              ],
            ),
            PasswordTextField(
              label: '비밀번호 확인',
              hint: '비밀번호를 한 번 더 입력해 주세요',
              onChanged: (v) => bloc.add(SignupPasswordConfirmChanged(v)),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => bloc.add(const SignupSubmitted()),
              error: passwordsMatch ? null : state.passwordConfirmError,
              success: passwordsMatch ? '비밀번호가 일치해요.' : null,
            ),
            // 입력 칸 묶음과 약관을 구분하도록 한 단계 더 띄운다. (22 + 10)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.s10),
              child: TermsAgreementCard(
                agreedTerms: state.agreedTerms,
                allAgreed: state.allAgreed,
                onAllToggled: () => bloc.add(const SignupTermsToggled()),
                onToggled: (term) => bloc.add(SignupTermToggled(term)),
                onView: (term) async {
                  final agreed = await TermsSheet.show(context, term);
                  if (agreed == true) {
                    bloc.add(SignupTermToggled(term, agreed: true));
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
