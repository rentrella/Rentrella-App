/// 서버 연동 설정 — `--dart-define`으로 주입한다.
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8888
/// flutter run --dart-define=USE_MOCK=true
/// ```
abstract final class ApiConfig {
  /// 기본값은 배포 서버
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://rentrella.https.gsmsv.site',
  );

  /// true면 서버 대신 Mock 리포지토리를 사용한다.
  static const useMock = bool.fromEnvironment('USE_MOCK');

  static const timeout = Duration(seconds: 10);
}
