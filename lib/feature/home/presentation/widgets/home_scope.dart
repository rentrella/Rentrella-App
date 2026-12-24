import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/push/push_registrar.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';
import 'package:rentrella/feature/my_page/bloc/notification_badge/notification_badge_cubit.dart';
import 'package:rentrella/feature/my_page/bloc/notification_setting/notification_setting_bloc.dart';
import 'package:rentrella/feature/my_page/bloc/profile/profile_cubit.dart';

/// `/main` 화면들이 함께 쓰는 서버 데이터([HomeBloc], 내 정보, 알림 설정).
/// 화면을 옮겨도 마지막으로 불러온 값이 남고, 로그인 화면으로 나가면 함께 버려진다.
/// 새로 받는 것은 각 화면이 들어올 때 요청한다.
class HomeScope extends StatelessWidget {
  const HomeScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => HomeBloc(
            umbrellaRepository: context.read(),
            weatherRepository: context.read(),
            preloaded: context.read<HomePreloader>().take(),
          ),
        ),
        // 마이페이지를 처음 열 때부터 값이 있도록 미리 받는다.
        BlocProvider(
          lazy: false,
          create: (context) =>
              ProfileCubit(profileRepository: context.read())..load(),
        ),
        BlocProvider(
          lazy: false,
          create: (context) =>
              NotificationBadgeCubit(notificationRepository: context.read())
                ..refresh(),
        ),
        BlocProvider(
          lazy: false,
          create: (context) =>
              NotificationSettingBloc(notificationRepository: context.read())
                ..add(const NotificationSettingStarted()),
        ),
      ],
      // 화면마다 따로 들으면 같은 토스트가 겹쳐 뜨므로 여기서 한 번만 듣는다.
      child: BlocListener<HomeBloc, HomeState>(
        listenWhen: (prev, curr) =>
            (curr.errorMessage != null &&
                prev.errorMessage != curr.errorMessage) ||
            (curr.notice != null && prev.notice != curr.notice),
        listener: (context, state) => state.errorMessage != null
            ? AppToast.show(
                context,
                state.errorMessage!,
                type: AppToastType.error,
              )
            : AppToast.show(context, state.notice!, type: AppToastType.success),
        child: _RefreshOnShow(child: child),
      ),
    );
  }
}

/// 앱이 화면에 떠 있는 동안 주기적으로 상태를 받고,
/// 뒤에 있다가 다시 보이면 바로 새로 불러온다. (연체 전환 등)
class _RefreshOnShow extends StatefulWidget {
  const _RefreshOnShow({required this.child});

  final Widget child;

  @override
  State<_RefreshOnShow> createState() => _RefreshOnShowState();
}

class _RefreshOnShowState extends State<_RefreshOnShow> {
  late final AppLifecycleListener _lifecycle;
  Timer? _poll;
  StreamSubscription<ForegroundPush>? _push;
  StreamSubscription<PushTarget>? _tap;

  /// 푸시를 눌러 들어왔으면 그 문의·신고 내역으로 보낸다.
  void _openPendingPush() {
    final target = pendingPushTarget;
    if (target == null || !mounted) return;
    pendingPushTarget = null;
    final router = GoRouter.of(context);
    final history = target.history;
    final route = history != null
        ? AppRoutes.inquiry
        : AppRoutes.notificationHistory;
    final query = history != null
        ? history.query
        : {
            // 서버가 알림 번호를 주지 않으면 가장 최근 알림을 펼친다.
            if (target.notificationId != null)
              'id': '${target.notificationId}'
            else ...{
              'latest': '1',
              if (target.message != null) 'msg': target.message!,
            },
          };
    // 이미 그 화면이면 그 자리에서 바꾸고, 아니면 위에 올려 뒤로 가면 돌아오게 한다.
    if (router.state.uri.path == route.fullPath) {
      router.goNamed(route.name, queryParameters: query);
    } else {
      router.pushNamed(route.name, queryParameters: query);
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(AppPolicy.homePollInterval, (_) {
      context.read<HomeBloc>().add(const HomePolled());
      context.read<NotificationBadgeCubit>().refresh();
    });
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () {
        context.read<HomeBloc>().add(const HomeStarted());
        context.read<NotificationBadgeCubit>().refresh();
        _startPolling();
      },
      onHide: () => _poll?.cancel(),
    );
    _startPolling();
    // 앱을 보고 있을 때 온 푸시는 시스템이 띄워 주지 않아 토스트로 알리고 점을 갱신한다.
    _push = foregroundPushes.listen((push) {
      if (!mounted) return;
      context.read<NotificationBadgeCubit>().refresh();
      final text = push.body ?? push.title;
      if (text != null) AppToast.show(context, text);
    });
    _tap = pushTaps.listen((_) => _openPendingPush());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPendingPush());
  }

  @override
  void dispose() {
    _push?.cancel();
    _tap?.cancel();
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
