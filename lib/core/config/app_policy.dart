/// 디자인·기획에서 아직 확정되지 않은 값 모음
///
/// 값이 정해지면 여기 한 곳만 고치면 된다. (메인 색은 `AppColors.primary` / `AppColors.action`)
class AppPolicy {
  AppPolicy._();

  /// 학교 이메일 도메인. 입력칸에는 아이디만 받고 뒤에 고정으로 붙인다.
  static const emailDomain = 'gsm.hs.kr';

  /// 비밀번호 길이 규칙
  ///
  /// 디자인 안내 문구와 서버 검증 모두 6~20자.
  static const passwordMinLength = 6;
  static const passwordMaxLength = 20;

  /// 홈 배너 숫자 표시 방식
  ///
  /// 미확정: 시안은 '12 / 12'와 '9 / 12'가 섞여 있다.
  /// true면 "대여 가능 수 / 전체 수", false면 "전체 수 / 전체 수"로 표시한다.
  static const bannerShowsAvailableCount = true;

  /// 인증번호 유효 시간
  static const verificationCodeLifetime = Duration(minutes: 3);

  /// 대여·반납을 요청한 뒤 서버가 닫는 시각을 줄 때까지 "여는 중"으로 기다려 주는 한도.
  /// 기기가 칸을 열었다고 보고해야 서버가 닫기 명령을 만든다.
  static const openingTimeout = Duration(seconds: 30);

  /// 앱이 떠 있는 동안 우산 목록·내 대여를 다시 받는 간격
  static const homePollInterval = Duration(seconds: 10);

  /// 문의 내용 최대 글자 수 (서버 제한과 같다)
  static const inquiryMaxLength = 2000;
}
