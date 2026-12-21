import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/feature/auth/core/data/repositories/auth_repository.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';
import 'package:rentrella/feature/splash/presentation/widgets/splash_rain.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// 첫 화면이 그려진 뒤 이만큼 기다렸다 애니메이션을 시작한다.
  /// 바로 시작하면 OS 시작 화면에 가려 앞부분이 잘린다.
  static const _startDelay = Duration(milliseconds: 700);

  /// 애니메이션 시작부터 다음 화면으로 넘어가기까지
  static const _duration = Duration(seconds: 2);

  Timer? _startTimer;

  static const _length = Duration(milliseconds: 1900);

  /// 빗속에서 아이콘(0.1초)이 내려앉고, 워드마크(0.55초) → 문구(0.75초)가 따라 나온다.
  late final _controller = AnimationController(vsync: this, duration: _length);

  /// 살짝 지나쳤다 돌아오는 스프링(아이콘)과 튀지 않는 스프링(글자)
  static final _bouncy = SpringSimulation(
    SpringDescription.withDampingRatio(mass: 1, stiffness: 170, ratio: 0.62),
    0,
    1,
    0,
  );
  static final _calm = SpringSimulation(
    SpringDescription.withDampingRatio(mass: 1, stiffness: 120, ratio: 1),
    0,
    1,
    0,
  );

  /// 시작 뒤 흐른 시간(초)
  double get _seconds =>
      _controller.value *
      _length.inMilliseconds /
      Duration.millisecondsPerSecond;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startTimer = Timer(_startDelay, () {
        _controller.forward();
        _route();
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 움직임 줄이기 설정이면 애니메이션 없이 바로 보여준다.
    if (MediaQuery.disableAnimationsOf(context)) _controller.value = 1;
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// 로그인 유지 토큰이 있으면 홈, 없으면 로그인으로 이동
  Future<void> _route() async {
    final authRepository = context.read<AuthRepository>();
    final preloader = context.read<HomePreloader>();
    final animation = Future<void>.delayed(_duration);
    var hasSession = await authRepository.hasSession();
    if (hasSession) {
      // 애니메이션이 도는 동안 홈 데이터를 받는다.
      await preloader.load();
      // 받는 중에 세션이 만료됐으면 토큰이 지워져 있다.
      hasSession = await authRepository.hasSession();
    }
    await animation;
    if (!mounted) return;
    context.goNamed(hasSession ? AppRoutes.home.name : AppRoutes.login.name);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: SplashRainPainter(
                    animation: _controller,
                    length: _length,
                    shieldRadius: AppSize.s120 / 2,
                  ),
                ),
              ),
            ),
          ),
          // 워드마크: 아래에서 떠오른다.
          Positioned(
            top: 166.r,
            left: 0,
            right: 0,
            child: Center(
              child: _Entrance(
                animation: _controller,
                progress: () => _at(_calm, 0.55),
                offset: Offset(0, 28.r),
                child: AppIcon.logoWordmark.icon(width: 231.r),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: .min,
              spacing: AppSpacing.s16,
              children: [
                // 아이콘: 위에서 내려앉으며 한 번 출렁인다.
                _Entrance(
                  animation: _controller,
                  progress: () => _at(_bouncy, 0.1),
                  offset: Offset(0, -96.r),
                  scaleFrom: 0.8,
                  child: AppIcon.logoIcon.icon(size: AppSize.s120),
                ),
                _Entrance(
                  animation: _controller,
                  progress: () => _at(_calm, 0.75),
                  offset: Offset(0, 20.r),
                  child: Text(
                    '비 오는 날의 우산 대여 서비스',
                    style: AppTextStyle.body1.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// [delay]초 뒤에 시작하는 스프링의 현재 위치. 끝에서는 정확히 1이다.
  double _at(SpringSimulation spring, double delay) {
    if (_controller.isCompleted) return 1;
    final t = _seconds - delay;
    return t <= 0 ? 0 : spring.x(t);
  }
}

/// [progress]를 따라 [offset]에서 제자리로 오며 나타나는 등장 효과
class _Entrance extends StatelessWidget {
  const _Entrance({
    required this.animation,
    required this.progress,
    required this.offset,
    required this.child,
    this.scaleFrom = 1,
  });

  final Animation<double> animation;
  final double Function() progress;
  final Offset offset;
  final double scaleFrom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = progress();
        return Opacity(
          // 스프링은 1을 넘나들어 투명도만 잘라 쓴다.
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: offset * (1 - value),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * value,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
