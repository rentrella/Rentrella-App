# 공통 위젯

위치: `lib/core/widgets/`

---

## BaseScaffold

모든 화면의 기본 Scaffold 래퍼.

```dart
BaseScaffold(
  appBar: AppBanner(),   // 선택
  body: ...,
  bottomNavigationBar: ...,  // 선택
)
```

- `backgroundColor` 기본값: `AppColors.bg_1`
- `resizeToAvoidBottomInset: false` 고정

---

## AppTextField

확정 디자인 입력칸 (높이 52 · 모서리 12 · 글자 16).

```dart
AppTextField(
  label: '학교 이메일',
  hint: '이메일을 입력해 주세요',
  prefixIcon: AppIcon.email,
  suffixText: '@${AppPolicy.emailDomain}', // 칸 안쪽 고정 글자
  onChanged: (v) => bloc.add(LoginEmailChanged(v)), // BLoC 화면은 onChanged 사용
  error: state.emailError,       // 빨간 테두리 + 경고 아이콘 문구
  success: '사용할 수 있는 이메일이에요.', // 초록 체크 문구
  helper: '메일이 안 왔다면 스팸함을 확인해 주세요.', // 회색 도움말
  suffix: IconButton(...),       // 칸 안쪽 오른쪽 위젯
  action: _ActionButton(...),    // 칸 바깥 오른쪽 버튼
  hide: true,                    // 비밀번호 숨김
  textInputAction: TextInputAction.next, // 엔터 시 다음 입력칸으로
  onSubmitted: (_) => bloc.add(const LoginSubmitted()), // 마지막 칸은 done + 제출
)
```

| prop | 설명 |
|------|------|
| `suffixText` | 칸 안쪽 오른쪽 고정 글자 (`@gsm.hs.kr`) |
| `suffix` | 칸 안쪽 오른쪽 위젯 (비밀번호 보기, 남은 시간) |
| `action` | 칸 바깥 오른쪽 버튼 (예: "다시 받기"). 칸과 같은 높이로 늘어난다 |
| `error` / `success` / `helper` | 칸 아래 한 줄. 이 순서로 하나만 보인다 |
| `hide` | `obscureText` 제어 |
| `onChanged` | 입력값 변경 콜백. BLoC 화면에서는 `controller` 대신 이벤트로 전달 |
| `textInputAction` | 키보드 엔터 동작. 폼 중간 칸은 `next`, 마지막 칸은 `done` |
| `onSubmitted` | 엔터 입력 콜백. 마지막 칸에서 폼 제출에 사용 |
| `keyboardType`, `inputFormatters`, `maxLength` | 입력 제한 |

`suffix`·`action` 버튼은 `ExcludeFocusTraversal`로 감싸져 있어 `next` 이동 시 건너뛰고 다음 입력칸으로 간다. `PasswordTextField`도 같은 두 prop을 전달한다.
칸 밖에서 같은 모양의 안내 문구가 필요하면 `AppFieldMessage.error/success/helper`를 쓴다.

---

## SubmitButton

화면 하단 주요 제출 버튼 (17/700 · 모서리 12).

```dart
SubmitButton(title: '로그인', onPressed: _validate)
SubmitButton(title: '확인', onPressed: null)  // 비활성
SubmitButton.small(title: '로그아웃', color: AppColors.danger, onPressed: _logout)  // 다이얼로그용 (14/700 · 모서리 8 · 세로 14)
```

- `onPressed != null` → 파란 그라데이션(`actionGradientStart` → `action`) + `AppShadow.submit`
- `onPressed == null` → 회색(`line`) 비활성

---

## PrimaryButton

단색 버튼. 기본은 우산 카드용(12/700 · 모서리 8), `PrimaryButton.large`는 상태 카드용(14/700 · 모서리 12).

```dart
PrimaryButton(label: '대여하기', onPressed: () {})
PrimaryButton.large(label: '반납하기', background: AppColors.g_2, onPressed: () {})
PrimaryButton.large(label: '보관함을 여는 중이에요', loading: true, onPressed: null) // 라벨 왼쪽에 14px 로딩 표시. 좁은 자리는 labelSize로 글자를 줄인다
PrimaryButton.large(label: '반납하기', background: AppColors.white, foreground: AppColors.action, onPressed: () {})
```

---

## SubElevatedButton

회색(`subL_4`) 배경 보조 버튼. 다이얼로그의 취소·돌아가기, 선택지 버튼에 사용.

```dart
SubElevatedButton(label: '취소', onPressed: () {})
SubElevatedButton(label: '알림 허용', onPressed: () {}, trailing: radioMark)
```

---

## AppBaseButton

`InkWell` 기반 최소 버튼 래퍼. 커스텀 버튼 구현 시 기반으로 사용.

```dart
AppBaseButton(
  onPressed: () {},
  radius: AppRadius.r8,
  child: Padding(...),
)
```

---

## AppTextButton

인라인 텍스트 링크 버튼.

```dart
AppTextButton(label: '로그인으로 돌아가기', color: AppColors.pD_3, onPressed: () {})
```

---

## AppBanner / AppBackBar

상단 바 2종. `BaseScaffold`가 본문 위에 그림자를 그려 준다.

```dart
BaseScaffold(appBar: const AppBanner(), body: ...)               // 로고 바 (로그인, 홈)
BaseScaffold(appBar: const AppBackBar(title: '마이 페이지'), body: ...) // 뒤로 가기 + 제목
```

- `AppBanner(suffix:, emphasis:)` — 높이 60, 로고 너비 128
- `AppBackBar(title:, onBack:, trailing:, emphasis:)` — 높이 56. `onBack`이 없으면 이전 화면으로 돌아간다

---

## AppDialog

로고 · 제목 · 닫기 버튼 헤더를 가진 다이얼로그 틀 (모서리 12). `AppDialog.show`로 띄우면 디자인 기준 배경 딤(`pMulk_1` 40%)이 적용된다.

```dart
AppDialog.show(context, AppDialog(
  title: Text('우산 대여하기', style: AppTextStyle.title1),
  children: [...],
));
```

- `padding` 기본 24
- 간격: 제목과 첫 본문 10, 본문 요소 사이 `spacing`(기본 12), 마지막 요소(버튼 줄) 앞 24
- 구현체: `BorrowDialog`(home, 우산 대여 확인), `LogoutDialog`(my_page). 다이얼로그 안 버튼은 `SubElevatedButton` + `SubmitButton.small`

---

## EmptyState

`core/widgets/empty_state.dart` — 목록이 비었을 때 가운데에 두는 연파랑 원 아이콘·제목·설명. 문의·신고 내역과 알림에서 쓴다.

## TickingBuilder

`core/widgets/ticking_builder.dart` — `builder`를 1초마다 다시 그린다. 남은 기간·연체 시간처럼 지금 시각으로 계산하는 표시에 쓴다.

## SheetFrame

`core/widgets/sheet/sheet_frame.dart` — 바텀시트 틀(손잡이·제목·안내 문구) 아래에 `children`을 쌓는다. `TextInputSheet`와 분실 신고 시트가 쓴다. 띄울 때는 `TextInputSheet.show`.

## TextInputSheet

아래에서 올라오는 긴 글 입력 시트. 제목, 안내 문구, 라벨 + 높이 140 입력칸 + 글자 수, 하단 버튼 하나. 입력값과 제출 상태는 호출하는 쪽 Bloc이 들고 있다.

```dart
TextInputSheet.show(context, (_) => BlocProvider(...)); // 딤(pMulk_1 40%) + 키보드 위로 밀림
TextInputSheet(
  title: '문의하기', description: '...', label: '문의 내용', hint: '...',
  maxLength: 1000, length: state.description.characters.length,
  onChanged: ..., submitLabel: '신고하기', submitColor: AppColors.danger, onSubmit: ...,
)
```

`submitColor`를 주면 단색, 없으면 파랑 그라데이션. `onSubmit`이 null이면 버튼이 꺼진다. 사용처: 문의하기.

## AppChip / AppIconBox

상태 라벨 칩과 색 배경 아이콘 박스. `UmbrellaStatusChip`·`UmbrellaStatusIcon`, `NotificationCard`가 내부적으로 사용한다.

```dart
AppChip(label: '연체됨', background: AppColors.r_3, color: AppColors.r_2)              // 12/600
AppChip(label: '준비됨', background: AppColors.pL_4, color: AppColors.action, small: true) // 10/600
UmbrellaStatusChip.fromStatus(status, small: true)
AppIconBox(icon: .umbrellaFold, background: AppColors.primary, size: AppSize.s12)
```

---

## AppCheckBoxTile / AppCheckMark / AppSwitch

위치: `core/widgets/inputs/`

```dart
AppCheckBoxTile(checked: keep, label: '로그인 유지', onChanged: (v) {})
AppCheckBoxTile(checked: all, label: '약관 전체 동의', bold: true, onChanged: (v) {})
AppCheckBoxTile(checked: a, label: '[필수] 서비스 이용약관', trailing: viewLink, onChanged: (v) {})
AppSwitch(value: on, onChanged: (v) {}, semanticLabel: '알림 받기')
```

- `AppCheckMark` — 22px 체크 표시만 필요할 때
- `AppSwitch` — 44 × 26, 켜짐은 `primary`

---

## auth 전용: AuthFormLayout / PasswordTextField

위치: `feature/auth/core/widgets/`

- `AuthFormLayout` — 인증 화면 공통 틀. `appBar`(기본 `AppBanner`, 뒤로 가기가 필요하면 `AppBackBar`), `step`(예: `'1 / 2 · 이메일 인증'`), `title`, `subtitle`, `fields`, `submitLabel`, `onSubmit`(null이면 비활성), `footerText`·`footerAction`·`onFooterAction`. 서버 오류는 화면에서 `AppToast`(error)로 알린다
- `AuthActionButton` — 필드 오른쪽 보조 버튼 (인증번호 받기·다시 받기)
- `CodeCountdown()` — 인증번호 칸 `suffix`에 넣는 남은 시간(mm:ss, `AppPolicy.verificationCodeLifetime`). 0이 되면 "만료". 재발송 때 `key`를 바꿔 다시 센다 (회원가입·비밀번호 재설정)
- `PasswordTextField` — 보기/숨기기 토글을 내부 상태로 가진 비밀번호 필드 (`onChanged` 지원)
- `PasswordStrengthBar(password:)` — 비밀번호 칸 아래 강도 막대 3칸과 안내 한 줄. 강도 계산은 `SecurityLevel.of`

---

## AppToast

위치: `core/widgets/app_toast.dart`

화면 위쪽(상단 바 아래)에 3초 동안 떴다 사라지는 안내 메시지. 디자인 시스템의 "Toast · 상태별"과 같은 모양이며, 스낵바(`ScaffoldMessenger`) 대신 쓴다.

```dart
AppToast.show(context, '우산을 대여했어요.', type: AppToastType.success);
AppToast.show(context, e.message, type: AppToastType.error);
AppToast.show(context, '알림 받기를 켰어요.'); // 기본 info
```

| type | 용도 | 색 |
|------|------|----|
| `error` | 요청 실패 | `danger` / `r_3` |
| `success` | 완료 (대여, 반납, 문의 접수, 인증 코드 발송) | `success` / `g_3` |
| `info` | 안내 (설정 변경) | `action` / `chipBlue` |
| `warning` | 주의 (반납 기한, 연체) | `o_2` / `warningSoft` |

- 흰 배경 · 모서리 10 · 36px 원 아이콘 · 14/600 문구 · 종류 색 그림자
- 새 토스트를 띄우면 떠 있던 토스트는 바로 사라진다.
- BLoC 결과는 `BlocListener`에서 띄운다. (예: `HomeState.notice`, `errorMessage`)
- 인증 화면의 입력 검증 에러는 토스트가 아니라 칸 아래에 표시한다.

---

## 위젯 추가 기준

- 2개 이상의 화면에서 동일한 UI가 반복되면 `core/widgets/`로 추출
- 특정 feature에서만 쓰이는 위젯은 `feature/<도메인>/core/widgets/` 또는 `presentation/` 내부에 private 클래스로 유지

---

## ReportButton · ClosingCountdown

- `ReportButton` (`core/widgets/buttons/`): 상태 칩 오른쪽의 원형(24px) 분실 신고 버튼. 빨간 경고 삼각형 아이콘(`warningTriangle`). 홈 상단과 마이페이지 현재 상태 카드에서 쓴다.
- `ClosingCountdown` (`core/widgets/umbrella/`): 서버가 알려준 `ClosingInfo`(`closesAt`·`closing`·`openingUntil`)로 단계(`ClosingPhase`: idle·opening·counting·closing)와 남은 초를 `builder`에 1초마다 넘긴다. 문구는 `ClosingPhase.label()`.

