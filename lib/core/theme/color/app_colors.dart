import 'dart:ui';

class AppColors {
  AppColors._();

  /// Neutral
  static const black = Color(0xff000000);
  static const mainText = Color(0xff111827);
  static const subD_1 = Color(0xff1F2937);
  static const subD_2 = Color(0xff374151);
  static const subD_3 = Color(0xff4B5563);
  static const subD_4 = Color(0xff6B7280);
  static const subL_1 = Color(0xff9AA8BC);
  static const subL_2 = Color(0xffAEB9C9);
  static const subL_3 = Color(0xffD9E1EC);
  static const subL_4 = Color(0xffEEF3F9);
  static const subL_5 = Color(0xffF7FBFF);
  static const white = Color(0xffFFFFFF);
  static const bg_1 = Color(0xffEEF2F7);

  /// Blue
  static const primary = Color(0xff5DAEEA);
  static const pD_1 = Color(0xff1D4ED8);
  static const pD_2 = Color(0xff2563EB);
  static const pD_3 = Color(0xff1E88E5);
  static const pD_4 = Color(0xff2697F2);
  static const pL_1 = Color(0xff2FB7F3);
  static const pL_2 = Color(0xff7DD3FC);
  static const pL_3 = Color(0xffBAE6FD);
  static const pL_4 = Color(0xffEAF8FF);
  static const pL_5 = Color(0xffEAEEFC);
  static const pMulk_1 = Color(0xff4A6FA5); // 다이얼로그 배경 딤

  /// Green
  static const g_1 = Color(0xff15803D);
  static const g_2 = Color(0xff16A34A);
  static const g_3 = Color(0xffDCFCE7);

  /// Red
  static const r_1 = Color(0xffB91C1C);
  static const r_2 = Color(0xffDC2626);
  static const r_3 = Color(0xffFEE2E2);
  static const o_1 = Color(0xffF86A2D);
  static const o_2 = Color(0xffC2410C); // 비밀번호 강도 보통
  static const o_3 = Color(0xffF59E0B); // 분실 신고 열쇠

  /// Semantic — 확정 디자인(Design System 보드 "현재 화면에서 쓰는 색")
  ///
  /// 화면 코드는 팔레트 이름 대신 아래 의미 이름을 우선 사용한다.
  /// 메인 색을 바꿀 때는 [primary](로고·강조 배경)와 [action]만 고치면 된다.
  static const action = pD_3; // 버튼·링크·포커스
  static const actionGradientStart = pD_4; // 제출 버튼 그라데이션 시작
  static const text = mainText; // 본문·제목
  static const textSub = subD_3; // 보조 설명
  static const textMuted = subD_4; // 라벨·캡션
  static const line = Color(0xffE5EBF2); // 구분선·비활성 배경
  static const disabledText = Color(0xff8A97A8); // 비활성 버튼 글자
  static const checkBorder = Color(0xffB5C0CF); // 체크박스 테두리
  static const surfaceSub = Color(0xffF3F6FB); // 정보 박스·알림 목록 배경
  static const fieldFill = Color(0xffF7FAFD); // 여러 줄 입력칸 배경
  static const chipBlue = Color(0xffE8F3FD); // 학번 칩 배경
  static const warningSoft = Color(0xffFFEDD5); // 주의 토스트 아이콘 배경
  static const cardBorder = Color(0xffE3EAF3); // 알림 카드 테두리
  static const pendingSoft = Color(0xffFEF3C7); // 문의 처리 중 배지 배경
  static const pending = Color(0xffB45309); // 문의 처리 중 글자
  static const answerBox = Color(0xffEEF6FE); // 관리자 답변 상자
  static const answerBorder = Color(0xffBFDDF8); // 펼친 문의 카드 테두리
  static const success = g_1; // 성공 안내 문구
  static const danger = r_2; // 오류·연체
  static const scrim = Color(0x73111827); // 바텀시트 딤 (45%)
}
