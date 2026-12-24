import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSpacing {
  AppSpacing._();

  static double get s1 => 1.r;
  static double get s2 => 2.r;
  static double get s4 => 4.r;
  static double get s6 => 6.r;
  static double get s8 => 8.r;
  static double get s10 => 10.r;
  static double get s12 => 12.r;
  static double get s14 => 14.r;
  static double get s16 => 16.r;
  static double get s18 => 18.r;
  static double get s20 => 20.r;
  static double get s22 => 22.r;
  static double get s24 => 24.r;
  static double get s28 => 28.r;
  static double get s32 => 32.r;
  static double get s36 => 36.r;
  static double get s40 => 40.r;
  static double get s44 => 44.r;
  static double get s48 => 48.r;
  static double get s52 => 52.r;
  static double get s56 => 56.r;
  static double get s60 => 60.r;
}

extension QuickGap on double {
  SizedBox get gapW => SizedBox(width: this);

  SizedBox get gapH => SizedBox(height: this);
}
