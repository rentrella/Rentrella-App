import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';

class AppTextStyle {
  AppTextStyle._();

  static const fontFamily = 'NotoSans';

  /// 확정 디자인 글자 8단계 (Design System 보드 "현재 화면에서 쓰는 크기")
  ///
  /// 새로 만드는 화면은 이 단계를 사용한다. 아래 h1~button2는 Figma 원본 스타일이다.
  static TextStyle _scale(double size, FontWeight weight, double height) =>
      TextStyle(
        color: AppColors.mainText,
        fontSize: size.sp,
        fontWeight: weight,
        height: height,
        fontFamily: fontFamily,
      );

  /// 26/700 화면 제목
  static TextStyle get screenTitle => _scale(26, FontWeight.w700, 1.3);

  /// 20/700 카드 제목·섹션·앱바 제목
  static TextStyle get section => _scale(20, FontWeight.w700, 1.2);

  /// 17/700 상태 카드 제목·제출 버튼
  static TextStyle get headline => _scale(17, FontWeight.w700, 1.3);

  /// 16/400 입력값·입력 힌트
  static TextStyle get input => _scale(16, FontWeight.w400, 1.3);

  /// 15/500 본문·체크박스 라벨
  static TextStyle get body => _scale(15, FontWeight.w500, 1.5);

  /// 14/600 필드 라벨·링크·보조 버튼
  static TextStyle get label => _scale(14, FontWeight.w600, 1.3);

  /// 13/500 도움말·오류·보조
  static TextStyle get caption => _scale(13, FontWeight.w500, 1.5);

  /// 12/500 메타 정보·칩
  static TextStyle get micro => _scale(12, FontWeight.w500, 1.5);

  /// H
  static TextStyle get h1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 36.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );

  /// Title
  static TextStyle get title1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 24.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get title2 => TextStyle(
    color: AppColors.mainText,
    fontSize: 22.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get title3 => TextStyle(
    color: AppColors.mainText,
    fontSize: 20.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );

  /// Body
  static TextStyle get body1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get body2 => TextStyle(
    color: AppColors.mainText,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get body3 => TextStyle(
    color: AppColors.mainText,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    height: 1.5,
    fontFamily: fontFamily,
  );
  static TextStyle get body4 => TextStyle(
    color: AppColors.mainText,
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
    height: 1.5,
    fontFamily: fontFamily,
  );

  /// Caption
  static TextStyle get caption1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 14.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get caption2 => TextStyle(
    color: AppColors.mainText,
    fontSize: 13.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get caption3 => TextStyle(
    color: AppColors.mainText,
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFamily: fontFamily,
  );

  /// Content
  static TextStyle get content1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFamily: fontFamily,
  );
  static TextStyle get content2 => TextStyle(
    color: AppColors.mainText,
    fontSize: 11.sp,
    fontWeight: FontWeight.w500,
    height: 1.5,
    fontFamily: fontFamily,
  );
  static TextStyle get content3 => TextStyle(
    color: AppColors.mainText,
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    height: 1.5,
    fontFamily: fontFamily,
  );
  static TextStyle get content4 => TextStyle(
    color: AppColors.mainText,
    fontSize: 9.sp,
    fontWeight: FontWeight.w600,
    height: 1.5,
    fontFamily: fontFamily,
  );
  static TextStyle get content5 => TextStyle(
    color: AppColors.mainText,
    fontSize: 7.sp,
    fontWeight: FontWeight.w500,
    height: 1.5,
    fontFamily: fontFamily,
  );
  static TextStyle get content6 => TextStyle(
    color: AppColors.mainText,
    fontSize: 6.sp,
    fontWeight: FontWeight.w400,
    height: 1.5,
    fontFamily: fontFamily,
  );

  /// Button
  static TextStyle get button1 => TextStyle(
    color: AppColors.mainText,
    fontSize: 15.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );

  static TextStyle get button2 => TextStyle(
    color: AppColors.mainText,
    fontSize: 12.sp,
    fontWeight: FontWeight.bold,
    height: 1.2,
    fontFamily: fontFamily,
  );
}
