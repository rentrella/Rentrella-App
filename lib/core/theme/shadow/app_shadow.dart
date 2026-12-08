import 'package:flutter/material.dart';

import '../color/app_colors.dart';

class AppShadow {
  AppShadow._();

  static const button = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 4,
    offset: Offset(0, 1),
    spreadRadius: 0,
  );

  static const soft = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 2,
    offset: Offset(0, 2),
    spreadRadius: 0,
  );

  static const card = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 4,
    offset: Offset(0, 1),
    spreadRadius: 0,
  );

  static const field = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 4,
    offset: Offset(0, 3),
    spreadRadius: 0,
  );

  /// ── 확정 디자인 (Design System 보드) ──

  /// 앱바 아래 그림자 (subL_3 60%, 옅게)
  static const appBar = BoxShadow(
    color: Color(0x99D9E1EC),
    blurRadius: 6,
    offset: Offset(0, 2),
  );

  /// 하단 고정 영역 위쪽 그림자 (앱바 그림자를 위로 뒤집은 값)
  static const bottomBar = BoxShadow(
    color: Color(0x99D9E1EC),
    blurRadius: 6,
    offset: Offset(0, -2),
  );

  /// 입력칸 (높이 52)
  static const input = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  /// 활성 제출 버튼
  static const submit = BoxShadow(
    color: Color(0x4D1E88E5),
    blurRadius: 8,
    offset: Offset(0, 3),
  );

  /// 다이얼로그
  static const dialog = BoxShadow(
    color: AppColors.subL_3,
    blurRadius: 2,
    offset: Offset(0, 4),
  );

  /// 우산 카드 (shadow-card-app)
  static const cardApp = [
    BoxShadow(color: Color(0x1A1E3C64), blurRadius: 12, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0F1E3C64), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// 마이페이지 섹션 카드 (shadow-section-app)
  static const sectionApp = [
    BoxShadow(color: Color(0x121E3C64), blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x0D1E3C64), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// 떠 있는 원형 버튼 (맨 위로)
  static const floating = [
    BoxShadow(color: Color(0x291E3C64), blurRadius: 10, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x1A1E3C64), blurRadius: 2, offset: Offset(0, 1)),
  ];
}
