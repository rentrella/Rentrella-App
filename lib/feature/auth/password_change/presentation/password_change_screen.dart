import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/app_text_field.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/feature/auth/core/auth_validators.dart';
import 'package:rentrella/feature/auth/core/widgets/auth_action_button.dart';
import 'package:rentrella/feature/auth/core/widgets/auth_form_layout.dart';
import 'package:rentrella/feature/auth/core/widgets/password_strength_bar.dart';
import 'package:rentrella/feature/auth/core/widgets/password_text_field.dart';
import 'package:rentrella/feature/auth/password_change/bloc/password_change_bloc.dart';

/// 비밀번호 재설정 — 이메일, 인증번호, 새 비밀번호를 한 화면에서 받는다.
/// 인증번호는 제출할 때 서버가 함께 확인한다.
class PasswordChangeScreen extends StatelessWidget {
  const PasswordChangeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PasswordChangeBloc(authRepository: context.read()),
      child: BlocListener<PasswordChangeBloc, PasswordChangeState>(
        listenWhen: (prev, curr) =>
            curr.codeRequestCount > prev.codeRequestCount,
        listener: (context, state) =>
            AppToast.show(context, '인증번호를 보냈어요.', type: AppToastType.success),
        child: const _PasswordChangeView(),
      ),
    );
  }
}

class _PasswordChangeView extends StatelessWidget {
  const _PasswordChangeView();

  /// 마이페이지에서 push로 진입한 경우 이전 화면으로, 아니면 로그인으로
  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.login.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PasswordChangeBloc>();

    return BlocConsumer<PasswordChangeBloc, PasswordChangeState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.bannerError != curr.bannerError,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          AppToast.show(context, '비밀번호를 바꿨어요.', type: AppToastType.success);
          _leave(context);
        } else if (state.bannerError != null) {
          // 서버 오류는 토스트로 알린다.
          AppToast.show(context, state.bannerError!, type: AppToastType.error);
        }
      },
      builder: (context, state) {
        final appBar = AppBackBar(
          title: '비밀번호 재설정',
          onBack: () => _leave(context),
        );

        final passwordsMatch =
            state.passwordConfirm.isNotEmpty &&
            state.password == state.passwordConfirm;

        return AuthFormLayout(
          appBar: appBar,
          title: '비밀번호를\n다시 만들어요',
          subtitle: '가입한 학교 이메일로 인증하고, 새 비밀번호를 한 번에 설정해요.',
          submitLabel: '비밀번호 바꾸기',
          onSubmit: state.canSubmit
              ? () => bloc.add(const PasswordChangeSubmitted())
              : null,
          footerText: '비밀번호가 기억났나요?',
          footerAction: '로그인',
          onFooterAction: () => context.goNamed(AppRoutes.login.name),
          fields: [
            AppTextField(
              label: '학교 이메일',
              hint: '이메일을 입력해 주세요',
              prefixIcon: AppIcon.email,
              suffixText: '@${AppPolicy.emailDomain}',
              keyboardType: TextInputType.emailAddress,
              inputFormatters: AuthValidators.emailIdFormatters,
              onChanged: (v) => bloc.add(
                PasswordChangeEmailChanged(AuthValidators.withDomain(v)),
              ),
              textInputAction: TextInputAction.next,
              error: state.emailError,
              success: state.codeSent && state.emailError == null
                  ? '인증번호를 보냈어요. 메일을 확인해 주세요.'
                  : null,
            ),
            AppTextField(
              label: '인증번호',
              hint: '6자리 입력',
              prefixIcon: AppIcon.key,
              keyboardType: TextInputType.number,
              inputFormatters: AuthValidators.codeFormatters,
              suffix: state.codeSent
                  ? _CodeCountdown(key: ValueKey(state.codeRequestCount))
                  : null,
              action: AuthActionButton(
                title: state.codeSent ? '다시 받기' : '인증번호 받기',
                onPressed: state.email.isEmpty
                    ? null
                    : () => bloc.add(const PasswordChangeCodeRequested()),
              ),
              onChanged: (v) => bloc.add(PasswordChangeCodeChanged(v)),
              textInputAction: TextInputAction.next,
              error: state.codeError,
              helper: state.codeSent ? '메일이 안 왔다면 스팸함을 확인해 주세요.' : null,
            ),
            Column(
              crossAxisAlignment: .stretch,
              spacing: AppSpacing.s18,
              children: [
                PasswordTextField(
                  label: '새 비밀번호',
                  hint:
                      '${AppPolicy.passwordMinLength}~'
                      '${AppPolicy.passwordMaxLength}자로 입력해 주세요',
                  onChanged: (v) => bloc.add(PasswordChangePasswordChanged(v)),
                  textInputAction: TextInputAction.next,
                  error: state.passwordError,
                ),
                PasswordStrengthBar(password: state.password),
              ],
            ),
            PasswordTextField(
              label: '새 비밀번호 확인',
              hint: '비밀번호를 한 번 더 입력해 주세요',
              onChanged: (v) =>
                  bloc.add(PasswordChangePasswordConfirmChanged(v)),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => bloc.add(const PasswordChangeSubmitted()),
              error: passwordsMatch ? null : state.passwordConfirmError,
              success: passwordsMatch ? '비밀번호가 일치해요.' : null,
            ),
          ],
        );
      },
    );
  }
}

/// 인증번호 남은 시간 (mm:ss). 다시 받으면 key가 바뀌어 처음부터 센다.
class _CodeCountdown extends StatefulWidget {
  const _CodeCountdown({super.key});

  @override
  State<_CodeCountdown> createState() => _CodeCountdownState();
}

class _CodeCountdownState extends State<_CodeCountdown> {
  late int _remaining = AppPolicy.verificationCodeLifetime.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) timer.cancel();
      setState(() => _remaining -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return Text(
      '$minutes:$seconds',
      semanticsLabel: '남은 시간 $minutes분 $seconds초',
      style: AppTextStyle.label.copyWith(color: AppColors.danger),
    );
  }
}
