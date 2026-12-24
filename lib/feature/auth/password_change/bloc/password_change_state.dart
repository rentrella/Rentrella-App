part of 'password_change_bloc.dart';

final class PasswordChangeState extends Equatable {
  const PasswordChangeState({
    this.email = '',
    this.code = '',
    this.password = '',
    this.passwordConfirm = '',
    this.codeSent = false,
    this.codeRequestCount = 0,
    this.emailError,
    this.codeError,
    this.passwordError,
    this.passwordConfirmError,
    this.bannerError,
    this.status = FormStatus.initial,
  });

  final String email;
  final String code;
  final String password;
  final String passwordConfirm;

  final bool codeSent;

  /// 인증번호를 보낸 횟수. 다시 받을 때마다 남은 시간 타이머를 새로 시작한다.
  final int codeRequestCount;

  final String? emailError;
  final String? codeError;
  final String? passwordError;
  final String? passwordConfirmError;
  final String? bannerError;

  final FormStatus status;

  /// 네 칸을 모두 채워야 하단 버튼이 켜진다.
  bool get canSubmit =>
      !status.isSubmitting &&
      email.isNotEmpty &&
      code.isNotEmpty &&
      password.isNotEmpty &&
      passwordConfirm.isNotEmpty;

  PasswordChangeState copyWith({
    String? email,
    String? code,
    String? password,
    String? passwordConfirm,
    bool? codeSent,
    int? codeRequestCount,
    ValueGetter<String?>? emailError,
    ValueGetter<String?>? codeError,
    ValueGetter<String?>? passwordError,
    ValueGetter<String?>? passwordConfirmError,
    ValueGetter<String?>? bannerError,
    FormStatus? status,
  }) => PasswordChangeState(
    email: email ?? this.email,
    code: code ?? this.code,
    password: password ?? this.password,
    passwordConfirm: passwordConfirm ?? this.passwordConfirm,
    codeSent: codeSent ?? this.codeSent,
    codeRequestCount: codeRequestCount ?? this.codeRequestCount,
    emailError: emailError != null ? emailError() : this.emailError,
    codeError: codeError != null ? codeError() : this.codeError,
    passwordError: passwordError != null ? passwordError() : this.passwordError,
    passwordConfirmError: passwordConfirmError != null
        ? passwordConfirmError()
        : this.passwordConfirmError,
    bannerError: bannerError != null ? bannerError() : this.bannerError,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [
    email,
    code,
    password,
    passwordConfirm,
    codeSent,
    codeRequestCount,
    emailError,
    codeError,
    passwordError,
    passwordConfirmError,
    bannerError,
    status,
  ];
}
