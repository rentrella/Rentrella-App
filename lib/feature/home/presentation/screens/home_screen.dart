import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/feature/loss_report/presentation/widgets/loss_report_sheet.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/app_banner.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/presentation/widgets/home_hero.dart';
import 'package:rentrella/feature/home/presentation/widgets/home_icon_button.dart';
import 'package:rentrella/feature/home/presentation/widgets/umbrella_card.dart';
import 'package:rentrella/feature/my_page/bloc/notification_badge/notification_badge_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const _HomeView();
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _scroll = ScrollController();

  /// 상단 영역을 지나 "우산 목록" 머리글이 위에 붙었는지
  bool _pinned = false;

  /// 이번 드래그가 맨 위에서 시작했는지. 중간에서 올라와 끝에 닿은 스크롤로는
  /// 날씨 영역이 늘어나지 않고, 맨 위에서 다시 당겨야 늘어난다.
  bool _overscrollAllowed = false;

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeStarted());
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onScrollNotification(ScrollNotification n) {
    if (n is ScrollStartNotification && n.depth == 0) {
      _overscrollAllowed = n.dragDetails != null && n.metrics.pixels <= 0;
    }
    return false;
  }

  void _onScroll() {
    final pinned = _scroll.offset >= HomeHero.height;
    if (pinned != _pinned) setState(() => _pinned = pinned);
  }

  /// 당겨서 새로고침. 불러오기가 끝날 때(실패 포함)까지 표시가 유지된다.
  Future<void> _refresh() {
    final done = Completer<void>();
    context.read<HomeBloc>().add(HomeStarted(done: done));
    return done.future;
  }

  void _toTop() => _scroll.animateTo(
    0,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeBloc>().state;
    final bloc = context.read<HomeBloc>();
    final myId = state.myRental.hasRental ? state.myRental.deviceId : null;

    final myStatus = state.myStatus;

    return BaseScaffold(
      backgroundColor: AppColors.white,
      appBar: AppBanner(suffix: const _HeaderActions(), emphasis: !_pinned),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            backgroundColor: AppColors.white,
            // 상단 영역(날씨) 안쪽에서 내려오도록 살짝 띄운다.
            displacement: AppSpacing.s40,
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScrollNotification,
              child: CustomScrollView(
                controller: _scroll,
                // 안드로이드에서도 당김 효과가 나도록 튕기는 스크롤을 쓴다.
                physics: _PullPhysics(
                  allowOverscroll: () => _overscrollAllowed,
                  parent: const AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // 맨 위에서 더 당기면 날씨 영역이 늘어났다가 놓으면 돌아온다.
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final stretch = constraints.overlap < 0
                          ? -constraints.overlap
                          : 0.0;
                      return SliverToBoxAdapter(
                        child: SizedBox(
                          height: HomeHero.height,
                          child: OverflowBox(
                            alignment: Alignment.bottomCenter,
                            minHeight: HomeHero.height + stretch,
                            maxHeight: HomeHero.height + stretch,
                            child: HomeHero(
                              weather: state.weather,
                              availableCount: state.availableCount,
                              total: state.total,
                              status: myStatus,
                              umbrellaId: myId,
                              onReturn: myId == null
                                  ? null
                                  : () => bloc.add(HomeUmbrellaReturned(myId)),
                              rentedAt: state.myRental.rentedAt,
                              dueAt: state.myRental.dueAt,
                              returnedAt: state.returnedAt,
                              onReport:
                                  myId == null ||
                                      state.myRental.rentalId == null
                                  ? null
                                  : () => showLossReportSheet(
                                      context,
                                      rentalId: state.myRental.rentalId!,
                                    ),
                              stretch: stretch,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  PinnedHeaderSliver(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        boxShadow: _pinned ? const [AppShadow.appBar] : null,
                      ),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s14,
                        AppSpacing.s16,
                        AppSpacing.s12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '우산 목록',
                              style: AppTextStyle.section.copyWith(
                                color: AppColors.subD_2,
                              ),
                            ),
                          ),
                          Text(
                            '총 ${state.total}개 중 ${state.availableCount}개 가능',
                            style: AppTextStyle.micro,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s4,
                      AppSpacing.s16,
                      AppSpacing.s24,
                    ),
                    sliver: ClosingCountdown(
                      openedAt: state.returnedAt,
                      builder: (context, lockSeconds) => SliverGrid.builder(
                        itemCount: state.umbrellas.length,
                        itemBuilder: (context, index) {
                          final item = state.umbrellas[index];
                          return UmbrellaCard.formMode(
                            item,
                            // 이미 빌린 우산이 있거나, 방금 반납한 칸이 잠기기 전이면 다른 칸은 빌릴 수 없다.
                            blocked:
                                myId != null ||
                                (lockSeconds != null &&
                                    item.id != state.returnedDeviceId),
                            onBorrow: () =>
                                bloc.add(HomeUmbrellaBorrowed(item.id)),
                            onReturn: () =>
                                bloc.add(HomeUmbrellaReturned(item.id)),
                            rentedAt: state.myRental.rentedAt,
                            returnedAt: item.id == state.returnedDeviceId
                                ? state.returnedAt
                                : null,
                          );
                        },
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.s10,
                          mainAxisSpacing: AppSpacing.s10,
                          mainAxisExtent: UmbrellaCard.height,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_pinned)
            Positioned(
              right: AppSpacing.s16,
              bottom: AppSpacing.s24,
              child: _ToTopButton(onPressed: _toTop),
            ),
        ],
      ),
    );
  }
}

/// 튕기는 스크롤. 기본보다 저항이 적어서, 당겨서 새로고침이 켜지는 거리까지
/// 손가락을 덜 끌어도 된다.
class _PullPhysics extends BouncingScrollPhysics {
  const _PullPhysics({required this.allowOverscroll, super.parent});

  /// 맨 위 너머로 당기는 것을 허용할지. false면 맨 위에서 멈춘다.
  final bool Function() allowOverscroll;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) => _PullPhysics(
    allowOverscroll: allowOverscroll,
    parent: buildParent(ancestor),
  );

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (allowOverscroll()) {
      return super.applyBoundaryConditions(position, value);
    }
    final min = position.minScrollExtent;
    // 맨 위에서 더 올라가려는 만큼을 막는다. (아래쪽 끝은 그대로 튕긴다)
    if (value < position.pixels && position.pixels <= min) {
      return value - position.pixels;
    }
    if (value < min && min < position.pixels) return value - min;
    return 0;
  }

  @override
  double frictionFactor(double overscrollFraction) =>
      0.85 * math.pow(1 - overscrollFraction, 2);
}

/// 상단 바 오른쪽 버튼 — 문의하기, 알림, 마이페이지
class _HeaderActions extends StatelessWidget {
  const _HeaderActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        HomeIconButton(
          icon: .bubbleChat,
          label: '문의하기',
          onPressed: () => context.pushNamed(AppRoutes.inquiry.name),
        ),
        HomeIconButton(
          icon: .bell,
          label: '알림',
          showBadge: context.select((NotificationBadgeCubit c) => c.state > 0),
          onPressed: () async {
            final badge = context.read<NotificationBadgeCubit>();
            await context.pushNamed(AppRoutes.notificationHistory.name);
            // 알림을 읽었을 수 있으니 돌아오면 다시 확인한다.
            if (!badge.isClosed) badge.refresh();
          },
        ),
        HomeIconButton(
          icon: .personOutline,
          iconSize: AppSize.s18,
          label: '마이페이지',
          // 마이페이지에서 분실 신고 등을 했을 수 있으니 돌아오면 다시 불러온다.
          onPressed: () async {
            final bloc = context.read<HomeBloc>();
            await context.pushNamed(AppRoutes.accountAndSetting.name);
            // 로그아웃으로 나갔다면 bloc은 이미 닫혀 있다.
            if (!bloc.isClosed) bloc.add(const HomeStarted());
          },
        ),
      ],
    );
  }
}

class _ToTopButton extends StatelessWidget {
  const _ToTopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '맨 위로',
      child: Container(
        width: AppSize.s44,
        height: AppSize.s44,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: AppShadow.floating,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(child: AppIcon.arrowUp.icon(size: AppSize.s20)),
          ),
        ),
      ),
    );
  }
}
