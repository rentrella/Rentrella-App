part of 'password_change_bloc.dart';

final class PasswordChangeState extends Equatable {
  const PasswordChangeState({
    this.email = '',
    this.code = '',
    this.password = '',
    this.passwordConfirm = '',
    this.codeSent = false,
    this.codeVerified = false,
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
  final bool codeVerified;

  /// 인증번호를 보낸 횟수. 다시 받을 때마다 남은 시간 타이머를 새로 시작한다.
  final int codeRequestCount;

  final String? emailError;
  final String? codeError;
  final String? passwordError;
  final String? passwordConfirmError;
  final String? bannerError;

  final FormStatus status;

  /// 인증을 마치면 2단계(새 비밀번호)로 넘어간다.
  int get step => codeVerified ? 2 : 1;

  /// 단계별로 필요한 칸을 채워야 하단 버튼이 켜진다.
  bool get canSubmit {
    if (status.isSubmitting) return false;
    if (step == 2) return password.isNotEmpty && passwordConfirm.isNotEmpty;
    return codeSent ? code.isNotEmpty : email.isNotEmpty;
  }

  PasswordChangeState copyWith({
    String? email,
    String? code,
    String? password,
    String? passwordConfirm,
    bool? codeSent,
    bool? codeVerified,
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
    codeVerified: codeVerified ?? this.codeVerified,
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
    codeVerified,
    codeRequestCount,
    emailError,
    codeError,
    passwordError,
    passwordConfirmError,
    bannerError,
    status,
  ];
}
