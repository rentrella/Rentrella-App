# iOS 배포 가이드

코드 쪽 설정은 끝나 있다. 아래는 **Apple 계정·Mac이 있어야 하는 작업**이다.

## 코드에 이미 반영된 것
- 최소 iOS 15.0 (Firebase SDK 요구), Swift Package Manager 사용(Podfile 없음)
- `Runner/Runner.entitlements` — 푸시(`aps-environment`). 스토어 서명 시 Xcode가 production으로 바꾼다
- `Info.plist` — `UIBackgroundModes: remote-notification`, `ITSAppUsesNonExemptEncryption=false`, iPhone 세로 고정
- `.github/workflows/ios-build.yml` — PR마다 macOS에서 서명 없는 빌드 확인

> 릴리즈 자동화(태그 푸시 → TestFlight)는 [release.md](release.md) 참고

## 직접 해야 하는 것
1. **Apple Developer Program 가입** (연 $99)
2. **번들 ID 결정** — 현재 `com.example.rentrella`(placeholder). 바꾸려면 `ios/Runner.xcodeproj`의 `PRODUCT_BUNDLE_IDENTIFIER`와 Android `applicationId`, Firebase 앱 등록을 함께 변경
3. **Apple Developer > Identifiers** 에서 App ID 생성, *Push Notifications* capability 체크
4. **APNs 인증 키(.p8) 발급** — Keys > + > Apple Push Notifications service. Key ID·Team ID 기록
5. **Firebase 콘솔** — 프로젝트 `rentrella-7c20a`에 iOS 앱 추가(번들 ID 동일) → `GoogleService-Info.plist` 다운로드, Project settings > Cloud Messaging > APNs 인증 키에 `.p8` 업로드
6. **`GoogleService-Info.plist`를 `ios/Runner/`에 넣고 Xcode에서 Runner 타깃에 추가**(Mac 필요, 또는 이 파일을 전달해주면 프로젝트 연결 작업 가능)
7. **App Store Connect** 에서 앱 생성(번들 ID 선택)
8. **빌드·업로드** — 아래 중 택1
   - Mac: Xcode에서 Runner > Signing & Capabilities에 Team 지정 → `flutter build ipa` → Transporter/Xcode Organizer로 업로드
   - Mac 없이: Codemagic(또는 GitHub Actions macOS)에 App Store Connect API 키로 자동 서명·TestFlight 업로드 설정
9. **TestFlight 테스트 → 심사 제출** (개인정보 처리방침 URL, 스크린샷 필요)
