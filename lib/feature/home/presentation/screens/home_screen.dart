import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/app_banner.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/presentation/widgets/home_hero.dart';
import 'package:rentrella/feature/home/presentation/widgets/home_icon_button.dart';
import 'package:rentrella/feature/home/presentation/widgets/umbrella_card.dart';
import 'package:rentrella/feature/inquiry/presentation/widgets/inquiry_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(
        umbrellaRepository: context.read(),
        weatherRepository: context.read(),
      )..add(const HomeStarted()),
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
        child: const _HomeView(),
      ),
    );
  }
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

  @override
  void initState() {
    super.initState();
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

    // 나의 상태: 서버는 대여 여부와 칸 번호만 주므로 연체 여부는 목록에서 찾는다.
    final myStatus = myId != null
        ? (state.umbrellas.any(
                (e) => e.id == myId && e.status == UmbrellaStatus.overdueByMe,
              )
              ? UmbrellaStatus.overdueByMe
              : UmbrellaStatus.rentingByMe)
        : (state.availableCount > 0
              ? UmbrellaStatus.ready
              : UmbrellaStatus.unavailable);

    return BaseScaffold(
      backgroundColor: AppColors.white,
      appBar: AppBanner(suffix: const _HeaderActions(), emphasis: !_pinned),
      body: Stack(
        children: [
          CustomScrollView(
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
                          locked: state.myRental.locked,
                          onLockChanged: myId == null
                              ? null
                              : (locked) => bloc.add(
                                  HomeUmbrellaLockChanged(myId, locked: locked),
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
          onPressed: () => showInquirySheet(context),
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
          // 마이페이지에서 반납했을 수 있으니 돌아오면 다시 불러온다.
          onPressed: () async {
            final bloc = context.read<HomeBloc>();
            await context.pushNamed(AppRoutes.accountAndSetting.name);
            bloc.add(const HomeStarted());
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
