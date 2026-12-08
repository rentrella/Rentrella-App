part of 'signup_bloc.dart';

final class SignupState extends Equatable {
  const SignupState({
    this.name = '',
    this.email = '',
    this.code = '',
    this.password = '',
    this.passwordConfirm = '',
    this.codeSent = false,
    this.agreedTerms = const {},
    this.nameError,
    this.emailError,
    this.codeError,
    this.passwordError,
    this.passwordConfirmError,
    this.bannerError,
    this.status = FormStatus.initial,
  });

  final String name;
  final String email;

  /// 이메일 인증코드
  final String code;
  final String password;
  final String passwordConfirm;

  final bool codeSent;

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
      name.trim().isNotEmpty &&
      email.isNotEmpty &&
      code.isNotEmpty &&
      password.isNotEmpty &&
      passwordConfirm.isNotEmpty;

  final String? nameError;
  final String? emailError;
  final String? codeError;
  final String? passwordError;
  final String? passwordConfirmError;
  final String? bannerError;

  final FormStatus status;

  SignupState copyWith({
    String? name,
    String? email,
    String? code,
    String? password,
    String? passwordConfirm,
    bool? codeSent,
    Set<SignupTerm>? agreedTerms,
    ValueGetter<String?>? nameError,
    ValueGetter<String?>? emailError,
    ValueGetter<String?>? codeError,
    ValueGetter<String?>? passwordError,
    ValueGetter<String?>? passwordConfirmError,
    ValueGetter<String?>? bannerError,
    FormStatus? status,
  }) => SignupState(
    name: name ?? this.name,
    email: email ?? this.email,
    code: code ?? this.code,
    password: password ?? this.password,
    passwordConfirm: passwordConfirm ?? this.passwordConfirm,
    codeSent: codeSent ?? this.codeSent,
    agreedTerms: agreedTerms ?? this.agreedTerms,
    nameError: nameError != null ? nameError() : this.nameError,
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
    name,
    email,
    code,
    password,
    passwordConfirm,
    codeSent,
    agreedTerms,
    nameError,
    emailError,
    codeError,
    passwordError,
    passwordConfirmError,
    bannerError,
    status,
  ];
}
