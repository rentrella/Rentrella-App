import 'package:flutter/services.dart';
import 'package:rentrella/core/config/app_policy.dart';

class AuthValidators {
  static const _domain = '@${AppPolicy.emailDomain}';

  static bool email(String value) =>
      RegExp('^s\\d{5}${RegExp.escape(_domain)}\$').hasMatch(value);

  /// 입력칸에 적은 아이디에 학교 도메인을 붙여 전체 이메일로 만든다.
  ///
  /// 전체 이메일을 붙여 넣은 경우 도메인이 두 번 붙지 않게 한다. 비어 있으면 빈 문자열.
  static String withDomain(String id) {
    var value = id.trim();
    if (value.endsWith(_domain)) {
      value = value.substring(0, value.length - _domain.length);
    }
    return value.isEmpty ? '' : '$value$_domain';
  }

  /// 이메일 아이디 칸 입력 제한 (영문·숫자만)
  static final emailIdFormatters = <TextInputFormatter>[
    _EmailIdFormatter(),
    LengthLimitingTextInputFormatter(20),
  ];

  /// 인증번호 칸 입력 제한 (숫자 6자리)
  static final codeFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(6),
  ];

  static bool password(String value) => RegExp(
    r'^(?=.*[a-zA-Z])(?=.*\d)[a-zA-Z\d!@#$%^&*()_+\-=]'
    '{${AppPolicy.passwordMinLength},${AppPolicy.passwordMaxLength}}\$',
  ).hasMatch(value);
}

/// 전체 이메일을 붙여 넣어도 아이디만 남긴다.
class _EmailIdFormatter extends TextInputFormatter {
  static final _notAllowed = RegExp(r'[^a-zA-Z0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final id = newValue.text.split('@').first.replaceAll(_notAllowed, '');
    if (id == newValue.text) return newValue;
    return TextEditingValue(
      text: id,
      selection: TextSelection.collapsed(offset: id.length),
    );
  }
}

class AuthErrors {
  static const email = '학교 이메일 아이디를 확인해 주세요. (예: s24017)';
  static const password =
      '영문과 숫자를 포함해 '
      '${AppPolicy.passwordMinLength}~${AppPolicy.passwordMaxLength}자로 입력해 주세요.';
  static const loginPassword = '비밀번호가 맞지 않아요. 다시 확인해 주세요.';
  static const passwordConfirm = '비밀번호가 서로 달라요.';
  static const code = '인증번호가 맞지 않아요. 다시 확인해 주세요.';

  /// 서버가 돌려주는 메시지(`ApiException._korean`)와 같아야 칸별로 나눠 보여줄 수 있다.
  static const emailNotRegistered = '가입되지 않은 이메일이에요. 회원가입을 먼저 해 주세요.';
  static const codeInvalid = '인증번호가 맞지 않거나 만료됐어요.';
  static const codeMissing = '인증번호를 먼저 받아 주세요.';
  static const codeRequired = '인증번호를 입력해 주세요.';
  static const terms = '필수 약관에 동의해 주세요.';
}
