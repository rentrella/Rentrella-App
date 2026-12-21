part of 'signup_bloc.dart';

final class SignupState extends Equatable {
  const SignupState({
    this.email = '',
    this.code = '',
    this.password = '',
    this.passwordConfirm = '',
    this.codeSent = false,
    this.codeRequestCount = 0,
    this.agreedTerms = const {},
    this.emailError,
    this.codeError,
    this.passwordError,
    this.passwordConfirmError,
    this.bannerError,
    this.status = FormStatus.initial,
  });

  final String email;

  /// 이메일 인증코드
  final String code;
  final String password;
  final String passwordConfirm;

  final bool codeSent;

  /// 인증번호를 보낸 횟수. 남은 시간 표시를 다시 시작하는 데 쓴다.
  final int codeRequestCount;

  /// 동의한 약관 항목
  final Set<SignupTerm> agreedTerms;

  /// 필수 약관에 모두 동의했는지
  bool get agreed =>
      SignupTerm.values.where((e) => e.required).every(agreedTerms.contains);

  /// 선택 항목까지 모두 동의했는지 ("약관 전체 동의" 체크 상태)
  bool get allAgreed => agreedTerms.length == SignupTerm.values.length;

  /// 모든 칸을 채우고 필수 약관에 동의해야 가입 버튼이 켜진다.
  bool get canSubmit =>
      !status.isSubmitting &&
      agreed &&
      email.isNotEmpty &&
      code.isNotEmpty &&
      password.isNotEmpty &&
      passwordConfirm.isNotEmpty;

  final String? emailError;
  final String? codeError;
  final String? passwordError;
  final String? passwordConfirmError;
  final String? bannerError;

  final FormStatus status;

  SignupState copyWith({
    String? email,
    String? code,
    String? password,
    String? passwordConfirm,
    bool? codeSent,
    int? codeRequestCount,
    Set<SignupTerm>? agreedTerms,
    ValueGetter<String?>? emailError,
    ValueGetter<String?>? codeError,
    ValueGetter<String?>? passwordError,
    ValueGetter<String?>? passwordConfirmError,
    ValueGetter<String?>? bannerError,
    FormStatus? status,
  }) => SignupState(
    email: email ?? this.email,
    code: code ?? this.code,
    password: password ?? this.password,
    passwordConfirm: passwordConfirm ?? this.passwordConfirm,
    codeSent: codeSent ?? this.codeSent,
    codeRequestCount: codeRequestCount ?? this.codeRequestCount,
    agreedTerms: agreedTerms ?? this.agreedTerms,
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
    agreedTerms,
    emailError,
    codeError,
    passwordError,
    passwordConfirmError,
    bannerError,
    status,
  ];
}
