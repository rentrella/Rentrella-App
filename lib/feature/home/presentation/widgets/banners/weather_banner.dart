import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rentrella/core/enum/weather_status.dart';

part 'weather_scene_data.dart';

/// 홈 상단의 날씨 장면. 캔버스 '메인 · 날씨' 보드의 402×288 좌표를 그대로 쓰고,
/// 영역에 꽉 차게 늘려 넘치는 부분은 자른다.
class WeatherBanner extends StatefulWidget {
  const WeatherBanner({super.key, required this.weather});

  final WeatherStatus weather;

  @override
  State<WeatherBanner> createState() => _WeatherBannerState();
}

class _WeatherBannerState extends State<WeatherBanner>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(WeatherBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weather != widget.weather) _run();
  }

  /// 날씨마다 한 바퀴 도는 시간이 다르다.
  void _run() {
    _controller
      ..duration = switch (widget.weather) {
        WeatherStatus.rainy => const Duration(milliseconds: 900),
        WeatherStatus.snowy => const Duration(seconds: 9),
        WeatherStatus.sunny => const Duration(seconds: 8),
        WeatherStatus.cloudy => const Duration(seconds: 18),
      }
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(painter: _ScenePainter(widget.weather, _controller)),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.weather, this.animation) : super(repaint: animation);

  final WeatherStatus weather;
  final Animation<double> animation;

  static const _design = Size(402, 288);

  /// 0~1로 반복
  double get _t => animation.value;
  double get _wave => math.sin(_t * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(
      size.width / _design.width,
      size.height / _design.height,
    );
    canvas
      ..translate(
        (size.width - _design.width * scale) / 2,
        (size.height - _design.height * scale) / 2,
      )
      ..scale(scale);

    final (top, bottom) = switch (weather) {
      WeatherStatus.rainy => (const Color(0xFF3F6FA8), const Color(0xFF2D5486)),
      WeatherStatus.cloudy => (
        const Color(0xFF7B8FA6),
        const Color(0xFF5F7390),
      ),
      WeatherStatus.sunny => (const Color(0xFF3D95E6), const Color(0xFF2B7BD0)),
      WeatherStatus.snowy => (const Color(0xFF6F8DB3), const Color(0xFF4F6F98)),
    };
    final rect = Offset.zero & _design;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ).createShader(rect),
    );

    switch (weather) {
      case WeatherStatus.rainy:
        _clouds(canvas, _rainClouds);
        _rain(canvas);
      case WeatherStatus.cloudy:
        _clouds(canvas, _greyClouds);
      case WeatherStatus.sunny:
        _sun(canvas);
        _clouds(canvas, _sunnyClouds);
        _hills(canvas, _greenHills);
      case WeatherStatus.snowy:
        _snow(canvas);
        _clouds(canvas, _snowClouds);
        _hills(canvas, _snowHills);
    }
  }

  /// 구름은 좌우로 천천히 흔들린다. 이웃한 구름은 반대로 움직인다.
  void _clouds(Canvas canvas, List<_Cloud> clouds) {
    for (final (i, cloud) in clouds.indexed) {
      final dx = _wave * (i.isEven ? 10 : -10);
      final (ex, ey, rx, ry) = cloud.base;
      // 겹친 부분이 진해지지 않게 한 덩어리로 합쳐 칠한다.
      final path = Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset(ex + dx, ey),
            width: rx * 2,
            height: ry * 2,
          ),
        );
      var shape = path;
      for (final (cx, cy, r) in cloud.puffs) {
        shape = Path.combine(
          PathOperation.union,
          shape,
          Path()
            ..addOval(Rect.fromCircle(center: Offset(cx + dx, cy), radius: r)),
        );
      }
      canvas.drawPath(
        shape,
        Paint()..color = Colors.white.withValues(alpha: cloud.opacity),
      );
    }
  }

  /// 빗줄기는 기울기를 따라 떨어지고, 바닥에는 물결이 번진다.
  void _rain(Canvas canvas) {
    const span = 320.0;
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final (x1, y1, x2, y2, opacity, width) in _raindrops) {
      final top = (y1 + _t * span + 24) % span - 24;
      final left = x1 + (x2 - x1) / (y2 - y1) * (top - y1);
      canvas.drawLine(
        Offset(left, top),
        Offset(left + x2 - x1, top + y2 - y1),
        paint
          ..strokeWidth = width
          ..color = Colors.white.withValues(alpha: opacity),
      );
    }
    for (final (i, (cx, cy, rx, ry)) in _ripples.indexed) {
      final p = (_t + i / _ripples.length) % 1;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: rx * 2 * (0.4 + p),
          height: ry * 2 * (0.4 + p),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: 0.45 * (1 - p)),
      );
    }
  }

  void _sun(Canvas canvas) {
    const center = Offset(337.68, 28.8);
    final glow = Rect.fromCircle(center: center, radius: 80.64 + _wave * 6);
    canvas
      ..drawCircle(
        center,
        glow.width / 2,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFF3B0), Color(0xE6FFE477), Color(0x00FFE477)],
            stops: [0, 0.35, 1],
          ).createShader(glow),
      )
      ..drawCircle(center, 28.8, Paint()..color = const Color(0xFFFFE477));
  }

  void _snow(Canvas canvas) {
    for (final (x, y, r, opacity) in _snowflakes) {
      canvas.drawCircle(
        Offset(
          x + math.sin(_t * 2 * math.pi * 2 + y) * 4,
          (y + _t * _design.height) % _design.height,
        ),
        r,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
  }

  void _hills(Canvas canvas, List<_Hill> hills) {
    for (final hill in hills) {
      // SVG의 `Q … T402 y`: 두 번째 곡선의 조절점은 첫 조절점을 뒤집은 점이다.
      final path = Path()
        ..moveTo(0, hill.startY)
        ..quadraticBezierTo(hill.cx, hill.cy, hill.midX, hill.midY)
        ..quadraticBezierTo(
          hill.midX * 2 - hill.cx,
          hill.midY * 2 - hill.cy,
          _design.width,
          hill.endY,
        )
        ..lineTo(_design.width, _design.height)
        ..lineTo(0, _design.height)
        ..close();
      canvas.drawPath(path, Paint()..color = hill.color);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.weather != weather;
}
