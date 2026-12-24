# 프로젝트 구조

## 디렉토리

```
lib/
├── core/
│   ├── enum/            # 공통 enum (FormStatus, LoadStatus 등)
│   ├── network/         # Dio 클라이언트, 토큰 저장소, 인증 인터셉터, ApiException
│   ├── routes/          # GoRouter 라우팅
│   ├── theme/           # 디자인 시스템 상수
│   └── widgets/         # 전역 공통 위젯
├── feature/
│   ├── auth/
│   │   ├── core/        # auth 내부 공통 (enum, widget)
│   │   ├── login/
│   │   ├── signup/
│   │   └── password_change/
│   ├── home/
│   ├── inquiry/     # 문의·신고 내역 화면 + 문의하기 바텀시트 (홈·마이페이지에서 진입)
│   ├── loss_report/ # 분실 신고 바텀시트 (마이페이지 현재 상태 카드)
│   ├── my_page/     # 마이페이지, 알림 (각각 별도 화면)
│   └── splash/
└── main.dart
```

각 화면 경로: `feature/<도메인>/<기능>/presentation/<기능>_screen.dart`

## 라우팅

패키지: `go_router` — `AppRoutes` enum으로 모든 라우트 관리 (`core/routes/app_route.dart`)

```dart
enum AppRoutes {
  splash,                              // /splash
  auth, main,                          // shell
  login, signup, passwordChange,       // /auth/*
  home, inquiry,                       // /main/* (문의·신고 내역)
  accountAndSetting, notificationHistory, // /main/* (마이페이지, 알림)
}
```

화면 이동: `context.goNamed(AppRoutes.xxx.name)`
초기 경로: `/splash` → 0.7초 뒤 애니메이션(빗방울·스프링) 시작, 2초 후 `/auth/login`

## Feature 레이어 패턴

상태관리: `flutter_bloc` (BLoC) + `equatable`.

```
feature/<도메인>/
├── data/
│   ├── models/          # 서버 응답 모델 (Equatable)
│   └── repositories/    # <이름>_repository.dart (interface) + api_<이름>_repository.dart + mock_<이름>_repository.dart
├── bloc/                # <이름>_bloc.dart + part '<이름>_event.dart' / '<이름>_state.dart'
└── presentation/
```

auth는 기능별로 `feature/auth/<기능>/bloc/`, 리포지토리는 `feature/auth/core/data/`에 둔다.

### 리포지토리

- 인터페이스(`abstract interface class`)와 `Api`·`Mock` 구현체를 분리한다. 목 데이터는 Mock 구현체 안에만 둔다.
- `main.dart`의 `MultiRepositoryProvider`에서 주입한다. 기본은 Api 구현체, `--dart-define=USE_MOCK=true`(또는 `App(useMock: true)`, 테스트)면 Mock 구현체를 쓴다.
- 실패는 `ApiException`(`core/network/api_exception.dart`)으로 던진다. Api 구현체는 요청을 `guardApi()`로 감싸 `DioException` → 서버 에러 바디의 `message`로 바꾸고, BLoC은 `on ApiException catch (e)`로 받아 `e.message`를 에러 상태(배너·스낵바)에 넣는다. (`AuthException`은 `ApiException`의 하위 타입)

| 리포지토리 | 위치 | 사용 BLoC |
|-----------|------|-----------|
| `AuthRepository` | `auth/core/data/repositories/` | `LoginBloc`, `SignupBloc`, `PasswordChangeBloc` (+ 로그아웃) |
| `UmbrellaRepository`, `WeatherRepository` | `home/data/repositories/` | `HomeBloc` |
| `InquiryRepository` | `inquiry/data/repositories/` | `InquiryBloc`(접수), `InquiryHistoryBloc`(내역) |
| `LossReportRepository` | `loss_report/data/repositories/` | `LossReportBloc` |
| `NotificationRepository` | `my_page/data/repositories/` | `NotificationHistoryBloc`, `NotificationSettingBloc` |

| 리포지토리 | Api 구현체 | 비고 |
|-----------|-----------|------|
| `AuthRepository` | `ApiAuthRepository` | `/auth/*`. 인증코드 확인 API가 없어 `verifyCode`는 형식만 확인, 실제 검증은 재설정 요청 시 서버가 한다 |
| `UmbrellaRepository` | `ApiUmbrellaRepository` | `GET /umbrella`(개수), `GET /umbrella/me`, `POST /umbrella/Rental`·`/return`. 칸 목록 API가 없어 목록은 Mock 칸 + 내 대여만 반영 (TODO) |
| `WeatherRepository`, `NotificationRepository`, `InquiryRepository` | — | 서버 미구현 → Mock 유지 |

## 서버 연동 (`core/network/`)

| 파일 | 역할 |
|------|------|
| `api_config.dart` | `API_BASE_URL`(기본 배포 서버 `https://rentrella.https.gsmsv.site`), `USE_MOCK` — `--dart-define`으로 주입 |
| `api_client.dart` | `createApiClient()` — Dio 생성 + `AuthInterceptor` 장착 |
| `auth_interceptor.dart` | `/auth/*` 외 요청에 `Authorization: Bearer` 부착. 401이면 `/auth/reissue`로 한 번 재발급 후 재시도, 실패하면 토큰 삭제 + 로그인 화면 이동 |
| `token_storage.dart` | `SecureTokenStorage`(flutter_secure_storage). 로그인 유지 체크 시에만 기기에 저장, 아니면 메모리. 스플래시는 저장된 토큰이 있으면 홈으로 이동 |
| `api_exception.dart` | `ApiException`, `guardApi()` |

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8888       # 로컬 서버(에뮬레이터)
flutter run --dart-define=USE_MOCK=true                            # 서버 없이
```

Api 구현체 테스트는 `test/helpers/fake_http_adapter.dart`(요청 기록 + 응답 등록)로 경로·바디·응답 파싱을 검증한다.

### 화면과 BLoC

- 화면(`StatelessWidget`)이 `BlocProvider`로 BLoC을 만들고(`context.read()`로 리포지토리 주입), 내부 `_XxxView`가 `BlocBuilder`/`BlocConsumer`로 그린다.
- 공유 BLoC: 여러 화면이 같은 서버 데이터를 보면 화면이 아니라 `ShellRoute`에서 만든다. `HomeBloc`·`ProfileCubit`·`NotificationSettingBloc`은 `MainRoute`의 `HomeScope`(`home/presentation/widgets/home_scope.dart`)가 제공한다. 화면에 들어오면 `HomeStarted`를 보내며, 이전에 불러온 값을 먼저 보여주고 새 값이 오면 바꾼다. 대여·반납 토스트도 `HomeScope`에서 한 번만 띄운다.
- 홈 데이터 미리 받기: 스플래시(저장된 세션이 있을 때)와 로그인 직후에 `HomePreloader.load()`(`home/data/home_preloader.dart`)로 받아 두고, `HomeScope`가 `HomeBloc`의 첫 상태로 넘긴다. 최대 3초만 기다리며 실패하면 홈이 직접 불러온다.
- 폼 입력은 `TextEditingController` 대신 `onChanged` → 이벤트로 BLoC state에 보관한다. 제출 결과(`FormStatus.success`)에 따른 화면 이동은 `BlocConsumer.listener`에서 처리한다.
- 순수 UI 상태(비밀번호 보기 토글, 약관 펼침, 스크롤 그림자, 애니메이션)는 위젯 로컬 상태로 둔다.
- 다이얼로그는 별도 route라 BLoC을 직접 찾지 못하므로 값과 콜백(`onChanged` 등)으로 전달한다.

auth 내부 공통은 `feature/auth/core/` 에 위치.
필드 우측 버튼(인증코드 발송·확인)은 `AuthActionButton`을 쓴다.
인증 화면(로그인·회원가입·비밀번호 재설정)은 `AuthFormLayout`으로 공통 레이아웃(상단 바·단계 표시·제목·폼·서버 에러 배너·하단 고정 버튼·하단 링크)을 구성하고, 화면은 필드만 가진다.

- 이메일 칸은 아이디만 입력받고(`suffixText: '@gsm.hs.kr'`), 화면에서 `AuthValidators.withDomain()`으로 전체 이메일을 만들어 BLoC에 넘긴다. BLoC state의 `email`은 항상 전체 이메일이다.
- 입력 검증 에러는 칸 아래에 표시한다(`AuthErrors`). 하단 버튼은 필요한 칸을 다 채워야 켜진다(state의 `canSubmit`). 배너(`bannerError`)는 서버 에러에만 쓴다.
- 비밀번호 길이·이메일 도메인·인증번호 유효 시간처럼 아직 확정되지 않은 값은 `core/config/app_policy.dart`(`AppPolicy`)에서만 바꾼다.
- 회원가입 약관 항목과 본문은 `auth/signup/signup_term.dart`(`SignupTerm`)에 있다. 화면은 `TermsAgreementCard`(동의 카드)와 `TermsSheet`(내용 바텀시트)를 쓴다.
- 비밀번호 재설정은 이메일·인증번호·새 비밀번호를 한 화면에서 받고, 인증번호는 제출 때 `/auth/password/reset`이 확인한다(서버에 코드 확인 전용 API가 없다). 틀린 인증번호·가입 안 된 이메일은 해당 칸 아래에 오류로 보여준다.

탭 페이지처럼 화면 일부를 채우는 페이지는 `presentation/pages/`, 화면 전용 위젯은 `presentation/widgets/`에 둔다.
- 서버 시각은 `parseServerDate()`(`core/network/server_date.dart`)로 읽는다. 서버가 UTC로 돌면서 시간대 표시 없이 보내므로, 표시가 없으면 UTC로 보고 기기 현지 시각으로 바꾼다. `DateTime.parse`를 직접 쓰지 않는다.

## 구현된 화면

| 화면 | 라우트 | 파일 |
|------|--------|------|
| 스플래시 | `/splash` | `splash/presentation/screens/splash_screen.dart` |
| 로그인 | `/auth/login` | `auth/login/presentation/login_screen.dart` |
| 회원가입 | `/auth/signup` | `auth/signup/presentation/signup_screen.dart` |
| 비밀번호 변경 | `/auth/password_change` | `auth/password_change/presentation/password_change_screen.dart` |
| 홈 | `/main/home` | `home/presentation/screens/home_screen.dart` |
| 문의·신고 내역 | `/main/inquiry` | `inquiry/presentation/screens/inquiry_history_screen.dart` |
| 마이페이지 | `/main/account_and_setting` | `my_page/presentation/screens/my_page_screen.dart` | (하단에 로그아웃·회원 탈퇴 메뉴. 대여·연체 중이면 탈퇴를 막고 토스트로 안내)
| 알림 | `/main/notification_history` | `my_page/presentation/screens/notification_screen.dart` |

홈은 상단 바(`AppBanner` + 문의하기·알림·마이페이지 `HomeIconButton`), `HomeHero`(날씨 배경 위 대여 가능 수·날씨·나의 대여 상태), 고정되는 "우산 목록" 머리글, 2열 `UmbrellaCard` 그리드로 구성한다. 알림 버튼은 `NotificationBadgeCubit`의 미확인 알림 수가 있으면 빨간 점을 보인다. 날씨 영역은 맨 위에서 시작한 드래그로만 늘어나고, 중간에서 올라와 끝에 닿은 스크롤은 거기서 멈춘다. 앱을 보는 중에 온 푸시는 토스트로 알린다. 목록 머리글이 위에 붙으면 "맨 위로" 버튼이 나타난다.
맨 위에서 더 당기면 `HomeHero`가 늘어났다가 놓으면 돌아온다(`SliverLayoutBuilder`의 `overlap` + `BouncingScrollPhysics`).
대여·연체 중에는 `HomeHero`와 `MyStateCard`에 반납하기 버튼과 분실 신고 버튼이 나온다. 잠금은 서버가 대여·반납 1분 뒤 자동으로 처리해 앱에 잠금 버튼이 없고, 그 동안은 반납 버튼 자리(우산 목록 카드 포함)에 "N초 후 보관함이 잠겨요"가 보인다(`ClosingCountdown`). 반납 직후도 같다(대여 버튼 자리). 닫히는 시각은 서버가 `/umbrella/me`·`/umbrella/slots`의 `closing`·`closesAt`으로 알려주고(`HomeState.closingOf`·`myClosing`·`returnClosing`), 앱은 단계(`ClosingPhase`)만 보여준다. 서버는 기기가 칸을 열었다고 보고한 뒤에야 닫기 명령을 만들므로, 요청 직후 그 시각이 오기 전에는 "보관함을 여는 중이에요"(로딩)를 `AppPolicy.openingTimeout`(30초)까지 보여주고, 시각이 지났는데 서버가 아직 `closing`이면 "보관함을 닫는 중이에요"를 보여준다. 반납 직후 칸은 서버가 알려주지 않아 앱이 `HomeState.returnedAt`·`returnedDeviceId`에 기록한다. `HomeHero`에는 구분선 아래 "반납 기한"·"남은 기간"(연체 시간) 두 칸이 붙는다.
기간은 `AppDateUtils.formatDuration()`("6일 3시간 5분")으로 쓰고, 지금 시각으로 계산하는 곳은 `TickingBuilder`로 감싸 자동 갱신한다(연체는 앞에 "+"). 서버 값은 앱이 다시 보일 때와 대여·반납 때 새로 받고, 떠 있는 동안 `AppPolicy.homePollInterval`(10초)마다 내 대여·칸 상태를 조용히 받는다(`HomeScope`, `HomePolled`). 홈을 맨 위에서 당기면 `RefreshIndicator`가 내려와 날씨까지 새로고침하고, 끝날 때까지 유지된다.
마이페이지 현재 상태 카드는 서버가 기한을 주면 대여 시작·반납 기한·남은 기간(연체는 연체 시간) 줄을 보여주고, 없으면 대여 가능·전체 우산 수를 보여준다. 나의 상태(`HomeState.myStatus`)는 `/umbrella/me`의 `status`를 따른다.

문의와 분실 신고는 `InquiryHistoryScreen`(`/main/inquiry`, 홈 상단 말풍선·마이페이지 "문의·신고 내역"에서 진입)에서 함께 보고(전체·문의·신고 탭, 최신순·오래된순·처리 중 먼저 정렬, 카드를 누르면 관리자 답변·처리 메모가 펼쳐짐. 두 목록은 `HistoryEntry`로 합친다), "새 문의하기"로 `showInquirySheet` 바텀시트를 연다. 분실 신고는 우산·열쇠 중 하나를 고르는 `SheetFrame`(core/widgets/sheet) 바텀시트이고(서버 `category`, 필수인 `description`은 앱이 "우산 분실 신고"처럼 채운다) `showLossReportSheet`(마이페이지 `MyStateCard`의 상태 칩 오른쪽 경고 버튼)이 연다.

마이페이지(`MyPageScreen`)는 `SectionCard` 세 개(프로필, `MyStateCard` 현재 상태, `MyMenuTile` 메뉴)로 구성한다. 현재 상태 카드는 홈과 같은 `HomeBloc`을 쓴다(아래 '공유 BLoC'). 프로필 값은 내 정보 API가 없어 자리 표시 문구다 (TODO).
알림(`NotificationScreen`)은 홈 상단 종 버튼과 마이페이지 "알림 내역" 메뉴에서 들어가는 별도 화면이다. 분류 탭(전체·미확인·대여·반납·서비스)은 불러온 페이지 안에서만 거르고, 카드를 누르면 내용이 펼쳐진다.
`MainRoute`(`/main`) 하위 라우트이므로 `path`는 `fullPath`가 아닌 상대 경로(`AppRoutes.xxx.path`)를 사용한다.

## 서버 연동 범위

| 기능 | API | 비고 |
|------|-----|------|
| 인증 | `/auth/*` | 영어 오류 문구는 `ApiException`에서 한국어로 바꾼다 |
| 우산 | `/umbrella/slots`, `/umbrella/me`, `/umbrella/Rental`, `/umbrella/return` | `/me`: 상태·대여 시작·반납 기한·`rentalId`·`closing`/`closesAt`(`locked`는 계정 대여 정지라 읽지 않음). `/slots`: 연체와 잠긴 사유, `closing`/`closesAt`. 칸별 대여자 이름은 없음 |
| 날씨 | `GET /weather` | 실패해도 홈은 표시 |
| 알림 | `GET /alarm`, `PATCH /alarm/{id}/read`, `PATCH·DELETE /alarm/read`, `PATCH /profile/notifications` | 읽음은 서버 `read`, 연체·반납 알림은 `deviceId`·기한 포함 |
| 문의 | `POST /inquiry`, `GET /inquiry/me` | 내용만 보냄 (유형 없음). 내역에 관리자 답변 표시 |
| 분실 신고 | `POST /umbrella/loss-reports`, `GET /umbrella/loss-reports/me` | 명세서에는 없고 백엔드 코드에만 있음 |
| 프로필 | `GET /profile` | 학년·반·번호·`registeredAt`(가입일자) |
| 잠금 | 없음 | 서버·기기가 대여 1분 뒤 자동으로 닫음. 앱은 남은 초만 표시 |

### 푸시 알림

`lib/core/push/push_registrar.dart`가 로그인·앱 시작 때 FCM 토큰을 `POST /alarm/push-tokens`에 등록하고, 로그아웃 때 `DELETE`로 해제한다.
푸시를 눌러 앱을 열면(`onMessageOpenedApp`·`getInitialMessage`) 데이터를 `PushTarget`으로 읽고(`pendingPushTarget`, `pushTaps`) `HomeScope`가 화면으로 보낸다.
- `inquiryId`(신고는 `lossReportId`)가 있으면 문의·신고 내역(`/main/inquiry?type=inquiry|report&id=N`)으로 가 그 카드를 펼치고 스크롤한다. 알림 화면의 문의 알림에도 "답변 보기" 버튼이 있다. `GET /alarm`의 `INQUIRY_*` 알림도 같은 `inquiryId`를 준다. 번호가 없으면 가장 최근에 답변된 문의를 펼친다.
- 그 외(연체·반납·관리자 메시지)는 알림 화면(`/main/notification_history?id=N`)으로 가 `notificationId`의 알림을 찾아 펼치고 읽음 처리한다(다른 페이지에 있으면 그 페이지를 연다). 서버 푸시에 `notificationId`가 없으면 그냥 알림 화면이 열린다.
서버와 같은 Firebase 프로젝트의 `android/app/google-services.json`이 있어야 동작한다. iOS는 APNs 설정이 아직 없다.
