# 테마 시스템

값 하드코딩 금지. 모든 색상·크기·간격은 아래 상수 클래스 사용.

## flutter_screenutil 적용

디자인 기준 해상도: **402 × 872 (width × height)**

- `AppSize`, `AppSpacing`, `AppRadius` — 값이 런타임에 `.r`로 스케일됨 (`static double get`)
- `AppTextStyle` — `fontSize`가 `.sp`로 스케일됨 (`static TextStyle get`)
- `main.dart` — `ScreenUtilInit(designSize: Size(402, 872))` 래핑

### 주의

`const EdgeInsets`, `const SizedBox` 등에서 위 상수를 사용하면 컴파일 오류 발생.
`const` 키워드를 제거하고 사용할 것.

## 디자인 기준

Claude 디자인 캔버스(App · Design System 페이지)가 기준이다. Figma 원본보다 글자와 입력칸이 커졌으므로,
새 화면은 아래 **의미 색**과 **글자 8단계**를 우선 사용한다. Figma 원본 스타일(`title1`, `content2` 등)은 기존 화면 호환용으로 남아 있다.

### 미확정 값

정해지지 않은 값은 한 곳에서 바꿀 수 있게 분리했다.

| 값 | 위치 |
|----|------|
| 메인 색 | `AppColors.primary`(로고·강조 배경), `AppColors.action`(버튼·링크·포커스) |
| 비밀번호 길이, 이메일 도메인, 홈 배너 숫자 표시, 인증번호 유효 시간 | `core/config/app_policy.dart` (`AppPolicy`) |

## 클래스 목록

| 클래스 | 파일 | 용도 |
|--------|------|------|
| `AppColors` | `theme/color/app_colors.dart` | 색상 |
| `AppTextStyle` | `theme/font/app_text_style.dart` | 텍스트 스타일 |
| `AppShadow` | `theme/shadow/app_shadow.dart` | 그림자 |
| `AppSpacing` | `theme/constants/app_spacing.dart` | 여백 (s1~s60) |
| `AppSize` | `theme/constants/app_size.dart` | 고정 크기 (s2~s88, s30 포함) |
| `AppRadius` | `theme/constants/app_radius.dart` | 모서리 반경 (r4~r60) |
| `AppIcon` | `theme/icon/app_icon.dart` | SVG 아이콘 enum |

## AppColors

```
Neutral: black, mainText, subD_1~4, subL_1~5, white, bg_1
Blue:    primary(#5DAEEA), pD_1~4, pL_1~5, pMulk_1(다이얼로그 딤)
Green:   g_1~3
Red:     r_1~3, o_1, o_2(비밀번호 강도 보통)
```

의미 색 (새 화면에서 우선 사용):

| 이름 | 값 | 용도 |
|------|----|------|
| `action` | #1E88E5 | 버튼·링크·포커스 테두리·체크박스 |
| `actionGradientStart` | #2697F2 | 제출 버튼 그라데이션 시작 |
| `text` / `textSub` / `textMuted` | #111827 / #4B5563 / #6B7280 | 본문 / 보조 설명 / 라벨·캡션 |
| `line` | #E5EBF2 | 구분선, 비활성 버튼 배경, 강도 막대 빈 칸 |
| `disabledText` | #8A97A8 | 비활성 버튼 글자 |
| `checkBorder` | #B5C0CF | 체크박스 테두리 |
| `surfaceSub` | #F3F6FB | 정보 박스, 알림 목록 배경 |
| `fieldFill` | #F7FAFD | 여러 줄 입력칸 배경 |
| `warningSoft` | #FFEDD5 | 주의 토스트 아이콘 배경 |
| `pendingSoft` / `pending` | #FEF3C7 / #B45309 | 문의 처리 중 배지 배경 / 글자 |
| `answerBox` / `answerBorder` | #EEF6FE / #BFDDF8 | 관리자 답변 상자 / 펼친 문의 카드 테두리 |
| `success` / `danger` | #15803D / #DC2626 | 성공 안내 / 오류·연체 |
| `scrim` | #111827 45% | 바텀시트 딤 |

주요 용도:
- 배경: `bg_1` (#EEF2F7)
- 기본 텍스트: `mainText` (#111827)
- 보조 텍스트: `subD_4`, `subL_1`
- 테두리 기본: `subL_3`
- 포커스/강조: `primary`
- 에러: `r_1`, `r_2`

## AppTextStyle

글자 8단계 (새 화면에서 우선 사용):

| 스타일 | 크기/굵기 | 용도 |
|--------|-----------|------|
| `screenTitle` | 26/700 | 화면 제목 |
| `section` | 20/700 | 카드 제목, 섹션, 앱바 제목 |
| `headline` | 17/700 | 상태 카드 제목, 제출 버튼 |
| `input` | 16/400 | 입력값, 입력 힌트 |
| `body` | 15/500 | 본문, 체크박스 라벨 |
| `label` | 14/600 | 필드 라벨, 링크, 보조 버튼 |
| `caption` | 13/500 | 도움말, 오류, 보조 |
| `micro` | 12/500 | 메타 정보, 칩 |

Figma 원본 스타일:

| 스타일 | 크기 | 굵기 | 용도 |
|--------|------|------|------|
| `title1` | 24px | bold | 화면 제목 |
| `title2` | 22px | bold | 섹션 제목 |
| `body3` | 15px | w500 | 본문 강조 |
| `body4` | 15px | w400 | 본문 |
| `caption1` | 14px | bold | |
| `content2` | 11px | w500 | 입력 필드 텍스트·힌트, 라벨 |
| `button1` | 15px | bold | 주요 버튼 |
| `button2` | 12px | bold | 보조 버튼 |

## AppShadow

| 상수 | offset | blur | 용도 |
|------|--------|------|------|
| `button` | (0, 1) | 4 | 버튼 |
| `card` | (0, 1) | 4 | 카드 |
| `soft` | (0, 2) | 2 | 탭바, 알림 카드 |
| `field` | (0, 3) | 4 | (Figma 원본) 텍스트 필드 |
| `appBar` | (0, 2) | 6 | 앱바 아래 (subL_3 60%) |
| `bottomBar` | (0, -2) | 6 | 하단 고정 버튼 영역 위쪽 (subL_3 60%) |
| `input` | (0, 2) | 4 | 입력칸 |
| `submit` | (0, 3) | 8 | 활성 제출 버튼 (action 30%) |
| `dialog` | (0, 0) | 20 | 다이얼로그 (흰색 60%) |
| `cardApp` | 2겹 | 12 / 2 | 우산 카드 (리스트) |
| `sectionApp` | 2겹 | 8 / 2 | 마이페이지 섹션 카드 (리스트) |
| `floating` | 2겹 | 10 / 2 | 맨 위로 버튼 (리스트) |

`cardApp`·`sectionApp`·`floating`은 `List<BoxShadow>`이므로 `boxShadow: AppShadow.cardApp`처럼 그대로 넣는다.

## AppIcon 사용법

```dart
AppIcon.email.icon(size: AppSize.s12)
AppIcon.lock.icon(size: AppSize.s16, color: AppColors.primary)
```

로고: `appLogo`(배너용 가로 로고), `logoIcon`(64 앱 아이콘), `logoWordmark`(Rentrella 워드마크, 스플래시)

아이콘 목록: `email`, `lock`, `key`, `visibility`, `visibilityOff`, `person`, `arrowBack`, `close`, `bell` 등
전체 목록: `theme/icon/app_icon.dart` 참고

## 앱(런처) 아이콘

- 원본은 `assets/icons/app_icon.svg`, 여기서 뽑은 1024px PNG가 `assets/app_icon/`에 있다 (앱 번들에는 포함되지 않음).
- Android 8 이상은 적응형 아이콘(배경 `#5DAEEA` + 우산 전경), 그 이하는 둥근 사각형 PNG, iOS는 꽉 찬 사각형 PNG를 쓴다.
- 아이콘이 바뀌면 `assets/app_icon/`의 PNG를 바꾼 뒤 `python tool/generate_app_icons.py`로 크기별 파일을 다시 만든다.
