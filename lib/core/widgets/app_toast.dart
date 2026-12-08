import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';

/// 토스트 종류 (디자인 시스템 "Toast · 상태별")
enum AppToastType {
  /// 입력·인증·요청 실패
  error(AppColors.danger, AppColors.r_3),

  /// 완료 (대여, 반납, 문의 접수)
  success(AppColors.success, AppColors.g_3),

  /// 안내 (설정 변경)
  info(AppColors.action, AppColors.chipBlue),

  /// 주의 (반납 기한, 연체)
  warning(AppColors.o_2, AppColors.warningSoft);

  const AppToastType(this.color, this.background);

  /// 아이콘과 그림자 색
  final Color color;

  /// 아이콘 원 배경
  final Color background;
}

/// 화면 위쪽에 잠깐 떴다 사라지는 안내 메시지. 스낵바 대신 쓴다.
///
/// ```dart
/// AppToast.show(context, '우산을 대여했어요.', type: AppToastType.success);
/// ```
///
/// 새 토스트를 띄우면 떠 있던 토스트는 바로 사라진다.
class AppToast extends StatefulWidget {
  const AppToast._({
    required this.message,
    required this.type,
    required this.onDone,
  });

  final String message;
  final AppToastType type;
  final VoidCallback onDone;

  /// 떠 있는 시간 (나타나고 사라지는 시간 포함)
  static const duration = Duration(milliseconds: 3000);

  static OverlayEntry? _current;

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _remove(_current);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => AppToast._(
        // 같은 문구를 연달아 띄워도 처음부터 다시 보이게 한다.
        message: message,
        type: type,
        onDone: () => _remove(entry),
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void _remove(OverlayEntry? entry) {
    if (entry == null) return;
    if (entry.mounted) entry.remove();
    if (identical(_current, entry)) _current = null;
  }

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast>
    with SingleTickerProviderStateMixin {
  // 타이머 대신 컨트롤러 하나로 등장·유지·퇴장을 모두 진행한다.
  late final _controller =
      AnimationController(vsync: this, duration: AppToast.duration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  late final _visible = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 8,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 84),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 8,
    ),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.type;

    return Positioned(
      // 상단 바 바로 아래
      top: MediaQuery.paddingOf(context).top + 68.r,
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _visible,
          builder: (context, child) => Opacity(
            opacity: _visible.value,
            child: Transform.translate(
              offset: Offset(0, -12 * (1 - _visible.value)),
              child: child,
            ),
          ),
          child: Center(
            child: Semantics(
              liveRegion: true,
              container: true,
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: .circular(10.r),
                    boxShadow: [
                      BoxShadow(
                        color: type.color.withValues(alpha: 0.16),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                      const BoxShadow(
                        color: Color(0x1A1E3C64),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s12,
                    AppSpacing.s12,
                    AppSpacing.s20,
                    AppSpacing.s12,
                  ),
                  child: Row(
                    mainAxisSize: .min,
                    spacing: AppSpacing.s12,
                    children: [
                      Container(
                        width: AppSize.s36,
                        height: AppSize.s36,
                        decoration: BoxDecoration(
                          shape: .circle,
                          color: type.background,
                        ),
                        alignment: .center,
                        child: type == AppToastType.error
                            ? AppIcon.alertOutline.icon(
                                size: AppSize.s20,
                                color: type.color,
                              )
                            : CustomPaint(
                                size: Size.square(AppSize.s20),
                                painter: _ToastIconPainter(type),
                              ),
                      ),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: AppTextStyle.label.copyWith(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 20 × 20 기준 선 아이콘 — 완료(체크), 안내(i), 주의(!)
class _ToastIconPainter extends CustomPainter {
  const _ToastIconPainter(this.type);

  final AppToastType type;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 20;
    final stroke = Paint()
      ..color = type.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = type.color;
    Offset p(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case AppToastType.success:
        canvas.drawPath(
          Path()
            ..moveTo(5 * s, 10.5 * s)
            ..lineTo(8.2 * s, 13.7 * s)
            ..lineTo(15 * s, 6.8 * s),
          stroke,
        );
      case AppToastType.info:
        canvas.drawLine(p(10, 9), p(10, 14.2), stroke);
        canvas.drawCircle(p(10, 5.8), 1.4 * s, dot);
      case AppToastType.warning || AppToastType.error:
        canvas.drawLine(p(10, 5.5), p(10, 10.7), stroke);
        canvas.drawCircle(p(10, 14.2), 1.4 * s, dot);
    }
  }

  @override
  bool shouldRepaint(_ToastIconPainter oldDelegate) => oldDelegate.type != type;
}
