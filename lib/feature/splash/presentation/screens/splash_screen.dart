import 'dart:async';

import 'package:flutter/material.dart';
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

  /// 워드마크(0.1~0.8초) → 아이콘(0.5~1.1초) → 문구(0.9~1.6초) 순으로 등장
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  Animation<double> _interval(double beginMs, double endMs) => CurvedAnimation(
    parent: _controller,
    curve: Interval(beginMs / 1600, endMs / 1600, curve: Curves.easeOut),
  );

  late final _wordmark = _interval(100, 800);
  late final _icon = _interval(500, 1100);
  late final _tagline = _interval(900, 1600);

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
    final (hasSession, _) = await (
      authRepository.hasSession(),
      Future<void>.delayed(_duration),
    ).wait;
    if (!mounted) return;
    context.goNamed(hasSession ? AppRoutes.home.name : AppRoutes.login.name);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // 워드마크: 왼쪽에서 들어온다.
          Positioned(
            top: 166.r,
            left: 0,
            right: 0,
            child: Center(
              child: _Entrance(
                animation: _wordmark,
                offset: Offset(-72.r, 0),
                child: AppIcon.logoWordmark.icon(width: 231.r),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: .min,
              spacing: AppSpacing.s16,
              children: [
                // 아이콘: 살짝 커지며 나타난다.
                FadeTransition(
                  opacity: _icon,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.85, end: 1.0).animate(_icon),
                    child: AppIcon.logoIcon.icon(size: AppSize.s120),
                  ),
                ),
                // 문구: 오른쪽에서 들어온다.
                _Entrance(
                  animation: _tagline,
                  offset: Offset(56.r, 0),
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
}

/// 옆에서 미끄러지며 나타나는 등장 효과
class _Entrance extends StatelessWidget {
  const _Entrance({
    required this.animation,
    required this.offset,
    required this.child,
  });

  final Animation<double> animation;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: offset * (1 - animation.value),
          child: child,
        ),
      ),
    );
  }
}
