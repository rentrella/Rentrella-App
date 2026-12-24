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
import 'package:rentrella/core/widgets/app_text_field.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/inputs/app_check_box.dart';
import 'package:rentrella/feature/auth/core/auth_validators.dart';
import 'package:rentrella/feature/auth/core/widgets/auth_form_layout.dart';
import 'package:rentrella/feature/auth/core/widgets/password_text_field.dart';
import 'package:rentrella/feature/auth/login/bloc/login_bloc.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(
        authRepository: context.read(),
        onLoggedIn: context.read<HomePreloader>().load,
      ),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LoginBloc>();

    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.bannerError != curr.bannerError,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          context.goNamed(AppRoutes.home.name);
        } else if (state.bannerError != null) {
          // 서버 오류는 토스트로 알린다.
          AppToast.show(context, state.bannerError!, type: AppToastType.error);
        }
      },
      builder: (context, state) => AuthFormLayout(
        title: '로그인',
        subtitle: '학교 계정으로 우산을 빌리고 반납해요.',
        submitLabel: '로그인',
        onSubmit: state.canSubmit
            ? () => bloc.add(const LoginSubmitted())
            : null,
        footerText: '처음 오셨나요?',
        footerAction: '회원가입',
        onFooterAction: () => context.goNamed(AppRoutes.signup.name),
        fields: [
          AppTextField(
            label: '학교 이메일',
            hint: '이메일을 입력해 주세요',
            prefixIcon: AppIcon.email,
            suffixText: '@${AppPolicy.emailDomain}',
            keyboardType: TextInputType.emailAddress,
            inputFormatters: AuthValidators.emailIdFormatters,
            onChanged: (v) =>
                bloc.add(LoginEmailChanged(AuthValidators.withDomain(v))),
            textInputAction: TextInputAction.next,
            error: state.emailError,
          ),
          PasswordTextField(
            label: '비밀번호',
            hint: '비밀번호를 입력해 주세요',
            onChanged: (v) => bloc.add(LoginPasswordChanged(v)),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => bloc.add(const LoginSubmitted()),
            error: state.passwordError,
          ),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Flexible(
                child: AppCheckBoxTile(
                  checked: state.keepLoggedIn,
                  label: '로그인 유지',
                  onChanged: (_) => bloc.add(const LoginKeepToggled()),
                ),
              ),
              TextButton(
                onPressed: () => context.goNamed(AppRoutes.passwordChange.name),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.action,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s8,
                  ),
                  minimumSize: Size.zero,
                  // 글자 링크는 밑줄 없이 색과 굵기로만 구분한다. (하단 안내 링크와 통일)
                  textStyle: AppTextStyle.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('비밀번호를 잊었어요'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
