import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/core/widgets/inputs/app_switch.dart';
import 'package:rentrella/feature/auth/core/data/repositories/auth_repository.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/loss_report/presentation/widgets/loss_report_sheet.dart';
import 'package:rentrella/feature/my_page/bloc/notification_setting/notification_setting_bloc.dart';
import 'package:rentrella/feature/my_page/bloc/profile/profile_cubit.dart';
import 'package:rentrella/feature/my_page/data/models/profile_model.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/dialogs/logout_dialog.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/dialogs/withdraw_dialog.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/my_menu_tile.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/my_state_card.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/section_card.dart';

/// 마이페이지 — 프로필, 현재 대여 상태, 메뉴
class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationSettingBloc, NotificationSettingState>(
      listenWhen: (prev, curr) => curr.byUser && prev.allowed != curr.allowed,
      listener: (context, state) =>
          AppToast.show(context, state.allowed ? '알림 받기를 켰어요.' : '알림 받기를 껐어요.'),
      child: const _MyPageView(),
    );
  }
}

class _MyPageView extends StatefulWidget {
  const _MyPageView();

  @override
  State<_MyPageView> createState() => _MyPageViewState();
}

class _MyPageViewState extends State<_MyPageView> {
  @override
  void initState() {
    super.initState();
    // 가진 값을 먼저 보여주고 뒤에서 새로 불러온다.
    context.read<HomeBloc>().add(const HomeStarted());
    context.read<ProfileCubit>().load();
    context.read<NotificationSettingBloc>().add(
      const NotificationSettingStarted(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeBloc>().state;
    final homeBloc = context.read<HomeBloc>();
    final setting = context.watch<NotificationSettingBloc>().state;
    final settingBloc = context.read<NotificationSettingBloc>();

    final myId = home.myRental.hasRental ? home.myRental.deviceId : null;
    final status = home.myStatus;

    return BaseScaffold(
      backgroundColor: AppColors.bg_1,
      appBar: const AppBackBar(title: '마이 페이지'),
      body: SingleChildScrollView(
        padding: .symmetric(vertical: AppSpacing.s12),
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.s14,
          children: [
            const _ProfileCard(),
            MyStateCard(
              status: status,
              availableCount: home.availableCount,
              total: home.total,
              umbrellaId: myId,
              rentedAt: home.myRental.rentedAt,
              dueAt: home.myRental.dueAt,
              closesAt: myId != null ? home.myClosesAt : home.returnClosesAt,
              // 홈의 우산 목록에서 고르도록 돌아간다.
              onBorrow: () {
                if (context.canPop()) context.pop();
              },
              onReturn: myId == null
                  ? null
                  : () => homeBloc.add(HomeUmbrellaReturned(myId)),
              // 서버가 대여 id를 내려줄 때만 분실 신고 버튼을 보여준다.
              onReport: myId == null || home.myRental.rentalId == null
                  ? null
                  : () => showLossReportSheet(
                      context,
                      rentalId: home.myRental.rentalId!,
                    ),
            ),
            SectionCard(
              padding: .symmetric(horizontal: AppSpacing.s20),
              child: Column(
                children: [
                  MyMenuTile(
                    icon: .bell,
                    label: '알림 내역',
                    onPressed: () =>
                        context.pushNamed(AppRoutes.notificationHistory.name),
                  ),
                  MyMenuTile(
                    icon: .bubbleChat,
                    label: '문의·신고 내역',
                    onPressed: () => context.pushNamed(AppRoutes.inquiry.name),
                  ),
                  MyMenuTile(
                    icon: .bell,
                    label: '알림 받기',
                    onPressed: () => settingBloc.add(
                      NotificationSettingChanged(!setting.allowed),
                    ),
                    trailing: ExcludeSemantics(
                      child: AppSwitch(
                        value: setting.allowed,
                        onChanged: (v) =>
                            settingBloc.add(NotificationSettingChanged(v)),
                      ),
                    ),
                  ),
                  MyMenuTile(
                    icon: .lock,
                    label: '비밀번호 변경',
                    onPressed: () =>
                        context.pushNamed(AppRoutes.passwordChange.name),
                  ),
                  MyMenuTile(
                    icon: .exit,
                    label: '로그아웃',
                    danger: true,
                    trailing: const SizedBox.shrink(),
                    onPressed: () => LogoutDialog.show(
                      context,
                      onLogout: () async {
                        await context.read<AuthRepository>().logout();
                        if (context.mounted) {
                          context.goNamed(AppRoutes.login.name);
                        }
                      },
                    ),
                  ),
                  MyMenuTile(
                    icon: .personRemove,
                    label: '회원 탈퇴',
                    danger: true,
                    divider: false,
                    trailing: const SizedBox.shrink(),
                    onPressed: () {
                      // 서버에 묻기 전에 앱이 아는 대여·연체 상태로 먼저 막는다.
                      if (status == UmbrellaStatus.rentingByMe ||
                          status == UmbrellaStatus.overdueByMe) {
                        AppToast.show(
                          context,
                          status == UmbrellaStatus.overdueByMe
                              ? '연체 중인 우산이 있어 탈퇴할 수 없어요. 먼저 반납해 주세요.'
                              : '대여 중인 우산이 있어 탈퇴할 수 없어요. 먼저 반납해 주세요.',
                          type: AppToastType.error,
                        );
                        return;
                      }
                      WithdrawDialog.show(
                        context,
                        onWithdraw: (password) => _withdraw(context, password),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _withdraw(BuildContext context, String password) async {
    final auth = context.read<AuthRepository>();
    try {
      await auth.withdraw(password: password);
    } on ApiException catch (e) {
      // 서버가 대여·연체 중이라며 거절한 경우 등
      if (context.mounted) {
        AppToast.show(context, e.message, type: AppToastType.error);
      }
      return;
    }
    if (context.mounted) context.goNamed(AppRoutes.login.name);
  }
}

/// 프로필 카드. 아직 받지 못했거나 서버가 주지 않는 값은 '-'로 둔다.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) =>
      _card(context.watch<ProfileCubit>().state);

  Widget _card(ProfileModel? profile) {
    return SectionCard(
      child: Column(
        spacing: AppSpacing.s16,
        children: [
          Row(
            spacing: AppSpacing.s14,
            children: [
              Container(
                width: AppSize.s64,
                height: AppSize.s64,
                decoration: const BoxDecoration(
                  shape: .circle,
                  color: AppColors.primary,
                ),
                alignment: .center,
                child: Text(
                  profile?.name.characters.firstOrNull ?? '-',
                  style: AppTextStyle.screenTitle.copyWith(
                    fontSize: 30.sp,
                    height: 1,
                    color: AppColors.white,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: AppSpacing.s6,
                  children: [
                    Text(
                      profile?.name ?? '-',
                      style: AppTextStyle.title2.copyWith(height: 1.2),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.chipBlue,
                        borderRadius: .circular(AppRadius.full),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      child: Text(
                        profile?.studentLabel ?? '-',
                        style: AppTextStyle.micro.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: AppColors.action,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: _InfoBox(label: '이메일', value: profile?.email ?? '-'),
              ),
              Expanded(
                child: _InfoBox(
                  label: '가입일자',
                  value: switch (profile?.joinedAt) {
                    final date? => DateFormat('yyyy-MM-dd').format(date),
                    null => '-',
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSub,
        borderRadius: .circular(AppRadius.r12),
      ),
      padding: .symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 3,
        children: [
          Text(
            label,
            style: AppTextStyle.micro.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
