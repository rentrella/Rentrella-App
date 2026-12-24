import 'package:rentrella/core/config/app_policy.dart';

/// 비밀번호 강도 (막대 1 · 2 · 3칸)
enum SecurityLevel {
  low('LOW', '약해요'),
  middle('MIDDLE', '보통이에요'),
  high('HIGH', '안전해요');

  final String value;
  final String label;

  const SecurityLevel(this.value, this.label);

  static final _letter = RegExp(r'[a-zA-Z]');
  static final _digit = RegExp(r'\d');
  static final _special = RegExp(r'[^a-zA-Z\d]');

  /// 이 길이 이상이고 영문·숫자·특수문자를 모두 쓰면 "안전해요"
  static const _strongLength = 10;

  /// 입력한 비밀번호의 강도. 비어 있으면 null
  static SecurityLevel? of(String password) {
    if (password.isEmpty) return null;

    final kinds = [
      _letter,
      _digit,
      _special,
    ].where((e) => e.hasMatch(password)).length;
    final longEnough = password.length >= AppPolicy.passwordMinLength;

    if (kinds == 3 && password.length >= _strongLength) return high;
    if (kinds >= 2 && longEnough) return middle;
    return low;
  }

  /// 강도를 올리려면 무엇을 하면 되는지 안내
  static String hintFor(String password) => switch (of(password)) {
    null =>
      '영문, 숫자, 특수문자를 섞어 '
          '${AppPolicy.passwordMinLength}~${AppPolicy.passwordMaxLength}자로 입력해 주세요.',
    high => '좋아요! 안전한 비밀번호예요.',
    _ =>
      _special.hasMatch(password) ? '조금 더 길게 만들면 안전해져요.' : '특수문자를 넣으면 더 안전해져요.',
  };
}
