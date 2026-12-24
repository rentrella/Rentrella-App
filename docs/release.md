# 릴리즈 자동화 (GitHub Actions)

`vX.Y.Z` 태그를 푸시하면 Android·iOS 워크플로가 함께 돈다. (`main` 머지 후 태그)

```powershell
git tag v1.0.0
git push origin v1.0.0
```

- 버전 이름 = 태그, 빌드 번호 = Actions 실행 번호(자동 증가)
- Secrets는 GitHub 저장소 → Settings → Secrets and variables → Actions → *New repository secret*
- 파일 → base64 변환(PowerShell): `[Convert]::ToBase64String([IO.File]::ReadAllBytes("파일경로")) | Set-Clipboard`
- Secrets가 없어도 워크플로는 실패하지 않는다 (Android는 debug 서명, iOS는 건너뜀)

## Android (`android-release.yml`)
결과: Release에 `app-release.apk`·`app-release.aab` 첨부. 스토어 업로드는 Play Console에서 AAB를 직접 올린다.

1. **업로드 키스토어 생성** (한 번만, 분실하면 복구 어려우니 안전하게 백업, 저장소에 커밋 금지)
   ```powershell
   keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Secrets 등록

| Secret | 값 |
|--------|----|
| `ANDROID_KEYSTORE_BASE64` | `upload.jks`의 base64 |
| `ANDROID_KEYSTORE_PASSWORD` | 키스토어 비밀번호 |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | 키 비밀번호 |
| `GOOGLE_SERVICES_JSON_BASE64` | `android/app/google-services.json`의 base64 (푸시용, 이 파일은 git에 없음) |

3. Play Console 개발자 계정(1회 $25) → 앱 생성 → Play App Signing 사용 → AAB 업로드
4. 출시 전 `applicationId`(`com.example.rentrella`)를 실제 값으로 바꿔야 한다. (예제 ID는 Play 업로드 불가)

## iOS (`ios-release.yml`)
Apple Developer 계정이 필요하다. 준비 순서는 `ios-deploy.md` 1~7번을 먼저 한 뒤:

1. **배포 인증서(Apple Distribution)**: 키체인이 있는 Mac이 없으면 OpenSSL로 CSR 생성 → developer.apple.com > Certificates에서 Apple Distribution 발급 → `.cer`를 `.p12`로 변환(비밀번호 설정)
2. **프로비저닝 프로파일**: Profiles > *App Store Connect* 유형, 위 App ID·인증서 선택 → `.mobileprovision` 다운로드
3. **App Store Connect API 키**: Users and Access > Integrations > Keys 에서 생성(권한 App Manager), `.p8` 다운로드(1회만 가능), Key ID·Issuer ID 기록
4. Secrets 등록

| Secret | 값 |
|--------|----|
| `IOS_CERTIFICATE_P12_BASE64` | `.p12`의 base64 |
| `IOS_CERTIFICATE_PASSWORD` | `.p12` 비밀번호 |
| `IOS_PROVISIONING_PROFILE_BASE64` | `.mobileprovision`의 base64 |
| `APPLE_TEAM_ID` | 10자리 Team ID |
| `ASC_KEY_ID` / `ASC_ISSUER_ID` | API 키 ID / Issuer ID |
| `ASC_PRIVATE_KEY_BASE64` | `.p8`의 base64 |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | `GoogleService-Info.plist`의 base64 (푸시용) |

5. 태그를 푸시하면 TestFlight에 빌드가 올라가고, App Store Connect > TestFlight에서 테스터를 초대한다.

> `GoogleService-Info.plist`는 Xcode 타깃에 등록돼야 앱에 포함된다. Mac 없이는 `project.pbxproj` 등록 작업이 필요하니 파일이 준비되면 알려 달라.
