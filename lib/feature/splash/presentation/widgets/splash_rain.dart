import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';

/// 스플래시의 비. 중력으로 떨어지고, 가운데 아이콘에 닿으면 우산처럼 튕겨 낸다.
///
/// 모든 위치를 흐른 시간만으로 계산해 상태가 없다. 끝날 때는 비가 그친다.
class SplashRainPainter extends CustomPainter {
  SplashRainPainter({
    required this.animation,
    required this.length,
    required this.shieldRadius,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Duration length;

  /// 화면 가운데에서 빗방울을 막는 반원의 반지름
  final double shieldRadius;

  static const _gravity = 1400.0;
  static const _count = 70;

  /// 아이콘이 내려앉은 뒤부터 빗방울을 막는다.
  static const _shieldFrom = 0.45;

  /// 씨앗을 고정해 매번 같은 비가 내린다.
  static final _drops = () {
    final random = Random(7);
    return [
      for (var i = 0; i < _count; i++)
        (
          x: random.nextDouble(),
          start: random.nextDouble() * 1.3 - 0.35,
          speed: 260 + random.nextDouble() * 240,
          tail: 10 + random.nextDouble() * 16,
          alpha: 0.18 + random.nextDouble() * 0.32,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final end = length.inMilliseconds / Duration.millisecondsPerSecond;
    final now = animation.value * end;
    final fade = ((end - now) / 0.45).clamp(0.0, 1.0);
    if (fade == 0) return;

    final center = size.center(Offset.zero);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;

    for (final drop in _drops) {
      final t = now - drop.start;
      if (t < 0) continue;
      final x = drop.x * size.width;
      final y = -20 + drop.speed * t + _gravity * t * t / 2;

      // 이 빗방울이 반원에 닿는 높이와 시각
      final dx = x - center.dx;
      if (dx.abs() < shieldRadius) {
        final hitY =
            center.dy - sqrt(shieldRadius * shieldRadius - dx * dx) - 18;
        final hitT =
            (-drop.speed +
                sqrt(drop.speed * drop.speed + 2 * _gravity * (hitY + 20))) /
            _gravity;
        if (drop.start + hitT >= _shieldFrom && t >= hitT) {
          _splash(canvas, Offset(x, hitY), dx / shieldRadius, t - hitT, fade);
          continue;
        }
      }

      if (y - drop.tail > size.height) continue;
      paint.color = AppColors.primary.withValues(alpha: drop.alpha * fade);
      canvas.drawLine(Offset(x, y - drop.tail), Offset(x, y), paint);
    }
  }

  /// 튕겨 나간 물방울 두 개가 포물선을 그리며 사라진다.
  void _splash(Canvas canvas, Offset from, double side, double t, double fade) {
    const life = 0.3;
    if (t > life) return;
    final paint = Paint()
      ..color = AppColors.primary.withValues(
        alpha: (1 - t / life) * 0.7 * fade,
      );
    for (final spread in const [-55.0, 55.0]) {
      final velocity = Offset(side * 110 + spread, -150);
      canvas.drawCircle(
        from + velocity * t + Offset(0, _gravity * t * t / 2),
        1.8,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SplashRainPainter oldDelegate) =>
      oldDelegate.shieldRadius != shieldRadius ||
      oldDelegate.animation != animation;
}
