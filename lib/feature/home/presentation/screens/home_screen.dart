import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/feature/loss_report/presentation/widgets/loss_report_sheet.dart';
import 'package:rentrella/core/config/app_policy.dart';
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

  /// 당겨서 새로고침이 진행 중인지
  bool _refreshing = false;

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

  void _onScroll() {
    final pinned = _scroll.offset >= HomeHero.height;
    if (pinned != _pinned) setState(() => _pinned = pinned);
  }

  /// 맨 위에서 충분히 당겼다 놓으면 새로 불러온다.
  Future<void> _refreshIfPulled() async {
    if (_refreshing ||
        !_scroll.hasClients ||
        _scroll.offset > -AppPolicy.pullToRefreshDistance) {
      return;
    }
    setState(() => _refreshing = true);
    final done = Completer<void>();
    context.read<HomeBloc>().add(HomeStarted(done: done));
    await done.future;
    if (mounted) setState(() => _refreshing = false);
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
          Listener(
            onPointerUp: (_) => _refreshIfPulled(),
            child: CustomScrollView(
              controller: _scroll,
              // 안드로이드에서도 당김 효과가 나도록 튕기는 스크롤을 쓴다.
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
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
                                myId == null || state.myRental.rentalId == null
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
                  sliver: SliverGrid.builder(
                    itemCount: state.umbrellas.length,
                    itemBuilder: (context, index) {
                      final item = state.umbrellas[index];
                      return UmbrellaCard.formMode(
                        item,
                        onBorrow: () => bloc.add(HomeUmbrellaBorrowed(item.id)),
                        onReturn: () => bloc.add(HomeUmbrellaReturned(item.id)),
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
              ],
            ),
          ),

          if (_refreshing)
            Positioned(
              top: AppSpacing.s10,
              left: 0,
              right: 0,
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  semanticsLabel: '새로고침 중',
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
          onPressed: () =>
              context.pushNamed(AppRoutes.notificationHistory.name),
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
