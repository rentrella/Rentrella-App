import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/enum/weather_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/utils/date_utils.dart';
import 'package:rentrella/core/widgets/buttons/primary_button.dart';
import 'package:rentrella/core/widgets/buttons/report_button.dart';
import 'package:rentrella/core/widgets/ticking_builder.dart';
import 'package:rentrella/core/widgets/umbrella/closing_countdown.dart';
import 'package:rentrella/core/widgets/umbrella/umbrella_status_chip.dart';
import 'package:rentrella/feature/home/data/models/weather_model.dart';
import 'package:rentrella/feature/home/presentation/widgets/banners/weather_banner.dart';

/// 홈 상단 영역 — 날씨 배경 위에 대여 가능 수, 날씨, 나의 대여 상태를 함께 보여준다.
///
/// [status]는 나의 상태: `ready`(대여 가능), `rentingByMe`, `overdueByMe`, `unavailable`.
class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.weather,
    required this.availableCount,
    required this.total,
    required this.status,
    this.umbrellaId,
    this.onReturn,
    this.rentedAt,
    this.dueAt,
    this.closing,
    this.onReport,
    this.stretch = 0,
  });

  /// null이면 날씨 줄을 숨기고 기본(비) 배경을 쓴다.
  final WeatherModel? weather;
  final int availableCount;
  final int total;
  final UmbrellaStatus status;

  /// 내가 대여 중인 우산 번호
  final int? umbrellaId;
  final VoidCallback? onReturn;

  /// 대여 시작 시각, 반납 기한
  final DateTime? rentedAt;
  final DateTime? dueAt;

  /// 방금 반납한 시각. 직후에는 잠금 카운트다운을 보여준다.
  final ClosingInfo? closing;

  /// 분실 신고 버튼을 눌렀을 때. null이면 버튼을 숨긴다.
  final VoidCallback? onReport;

  /// 맨 위에서 더 당겼을 때 늘어나는 높이. 놓으면 0으로 돌아온다.
  final double stretch;

  /// 기본 높이 (늘어나지 않았을 때)
  static double get height => 304.r;

  @override
  Widget build(BuildContext context) {
    const white = AppColors.white;

    return SizedBox(
      height: height + stretch,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: WeatherBanner(
              weather: weather?.status ?? WeatherStatus.rainy,
            ),
          ),
          // 아래쪽이 흰 배경으로 자연스럽게 이어지도록 서서히 희게 덮는다.
          // 흐림 효과(BackdropFilter)는 시작 지점에 가로선이 생겨 쓰지 않는다.
          // 맨 아래는 완전히 희게 끝나 아래 머리글과의 경계가 보이지 않는다.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 56.r,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      white.withValues(alpha: 0),
                      white.withValues(alpha: 0.12),
                      white.withValues(alpha: 0.45),
                      white.withValues(alpha: 0.85),
                      white,
                    ],
                    stops: const [0, 0.3, 0.6, 0.85, 0.96],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s28,
              AppSpacing.s24,
              // 나의 상태 줄이 아래쪽 흰 그라데이션에 묻히지 않도록 띄운다.
              AppSpacing.s32,
            ),
            child: Column(
              crossAxisAlignment: .stretch,
              mainAxisAlignment: .spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: .end,
                  spacing: AppSpacing.s12,
                  children: [
                    _Count(available: availableCount, total: total),
                    if (weather != null)
                      Expanded(
                        child: Align(
                          alignment: .bottomRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _WeatherLine(weather: weather!),
                          ),
                        ),
                      ),
                  ],
                ),
                _MyState(
                  status: status,
                  umbrellaId: umbrellaId,
                  onReturn: onReturn,
                  dueAt: dueAt,
                  closing: closing,
                  onReport: onReport,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.available, required this.total});

  final int available;
  final int total;

  @override
  Widget build(BuildContext context) {
    final big = AppPolicy.bannerShowsAvailableCount ? available : total;

    return Semantics(
      label: '현재 대여 가능한 우산 $total개 중 $available개',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            available > 0 ? '현재 대여 가능' : '현재 대여 불가능',
            style: AppTextStyle.caption.copyWith(color: AppColors.white),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$big',
                  style: TextStyle(fontSize: 36.sp),
                ),
                TextSpan(
                  text: ' / $total',
                  style: TextStyle(
                    fontSize: 22.sp,
                    color: AppColors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            style: AppTextStyle.screenTitle.copyWith(
              color: AppColors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherLine extends StatelessWidget {
  const _WeatherLine({required this.weather});

  final WeatherModel weather;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.micro.copyWith(
      color: AppColors.white,
      fontWeight: FontWeight.w400,
    );
    final temperature = NumberFormat('0.#').format(weather.temperature);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s4),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .end,
        spacing: AppSpacing.s2,
        children: [
          Row(
            mainAxisSize: .min,
            spacing: AppSpacing.s6,
            children: [
              switch (weather.status) {
                WeatherStatus.rainy => AppIcon.rain,
                WeatherStatus.cloudy => AppIcon.cloudy,
                WeatherStatus.sunny => AppIcon.sunny,
                WeatherStatus.snowy => AppIcon.snow,
              }.icon(color: AppColors.white, size: AppSize.s16),
              Text('현재 날씨: ${weather.status.label}', style: style),
              Text('•', style: style),
              (weather.temperature > 25
                      ? AppIcon.temperatureHigh
                      : AppIcon.temperatureLow)
                  .icon(color: AppColors.white, size: AppSize.s16),
              Text('$temperature°C', style: style),
            ],
          ),
          Row(
            mainAxisSize: .min,
            spacing: AppSpacing.s4,
            children: [
              AppIcon.waterDropOutline.icon(
                color: AppColors.white,
                size: AppSize.s16,
              ),
              Text(
                '강수량 ${NumberFormat('0.#').format(weather.precipitation)}mm',
                style: style,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 나의 대여 상태 한 줄 (+ 대여·연체 중이면 반납 버튼)
class _MyState extends StatelessWidget {
  const _MyState({
    required this.status,
    this.umbrellaId,
    this.onReturn,
    this.dueAt,
    this.closing,
    this.onReport,
  });

  final UmbrellaStatus status;
  final int? umbrellaId;
  final VoidCallback? onReturn;
  final DateTime? dueAt;
  final ClosingInfo? closing;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final name = '우산 #${NumberFormat('00').format(umbrellaId ?? 0)}';
    final (icon, title, description) = switch (status) {
      UmbrellaStatus.rentingByMe => (
        AppIcon.umbrellaOpen,
        '$name 대여 중',
        '남은 대여 기간에 맞춰 제시간에 반납해 주세요.',
      ),
      UmbrellaStatus.overdueByMe => (
        AppIcon.umbrellaFlipped,
        '$name 연체 중',
        '연체 기간에 따라 패널티가 부과될 예정이에요.',
      ),
      UmbrellaStatus.ready => (
        AppIcon.umbrellaFold,
        '우산 대여가 가능해요!',
        '대여하면 반납까지 남은 기간을 알려드릴게요.',
      ),
      _ => (AppIcon.umbrellaRolled, '대여 가능한 우산이 없어요', '지금은 우산을 대여할 수 없어요.'),
    };
    final returnColor = switch (status) {
      UmbrellaStatus.rentingByMe => AppColors.g_2,
      UmbrellaStatus.overdueByMe => AppColors.r_2,
      _ => null,
    };

    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.s12,
      children: [
        if (returnColor != null)
          ClosingCountdown(
            info: closing,
            builder: (context, phase, seconds) => phase != ClosingPhase.idle
                ? PrimaryButton.large(
                    label: phase.label(seconds),
                    loading: phase != ClosingPhase.counting,
                    background: AppColors.white.withValues(alpha: 0.3),
                    foreground: AppColors.white,
                    onPressed: null,
                  )
                : PrimaryButton.large(
                    label: '반납하기',
                    background: AppColors.white,
                    foreground: returnColor,
                    onPressed: onReturn,
                  ),
          )
        else if (closing != null)
          ClosingCountdown(
            info: closing,
            builder: (context, phase, seconds) => phase != ClosingPhase.idle
                ? PrimaryButton.large(
                    label: phase.label(seconds),
                    loading: phase != ClosingPhase.counting,
                    background: AppColors.white.withValues(alpha: 0.3),
                    foreground: AppColors.white,
                    onPressed: null,
                  )
                : const SizedBox.shrink(),
          ),
        Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.25),
                borderRadius: .circular(AppRadius.r14),
              ),
              child: icon.icon(color: AppColors.white, size: AppSize.s24),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: AppSpacing.s2,
                children: [
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.headline.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      UmbrellaStatusChip.fromStatus(status),
                      if (returnColor != null && onReport != null)
                        ReportButton(onPressed: onReport!),
                    ],
                  ),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.micro.copyWith(
                      color: AppColors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  if (returnColor != null && dueAt != null)
                    TickingBuilder(
                      builder: (context) => _Period(
                        dueAt: dueAt!,
                        overdue: status == UmbrellaStatus.overdueByMe,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 구분선 아래 "반납 기한"과 "남은 기간"(연체 중에는 "연체 시간") 두 칸
class _Period extends StatelessWidget {
  const _Period({required this.dueAt, required this.overdue});

  final DateTime dueAt;
  final bool overdue;

  static final _format = DateFormat('MM-dd HH:mm');

  /// 파란 배경에서 읽히는 연체 글자색
  static const _overdueText = Color(0xFFFF6B6B);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: AppSpacing.s6),
      padding: EdgeInsets.only(top: AppSpacing.s8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.white.withValues(alpha: 0.3)),
        ),
      ),
      child: Wrap(
        spacing: AppSpacing.s24,
        runSpacing: AppSpacing.s4,
        children: [
          _item('반납 기한', _format.format(dueAt)),
          overdue
              ? _item(
                  '연체 시간',
                  '+${AppDateUtils.formatDuration(now.difference(dueAt))}',
                  color: _overdueText,
                )
              : _item(
                  '남은 기간',
                  AppDateUtils.formatDuration(dueAt.difference(now)),
                ),
        ],
      ),
    );
  }

  Widget _item(String label, String value, {Color color = AppColors.white}) {
    final style = AppTextStyle.micro.copyWith(
      fontSize: 11.sp,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.white.withValues(alpha: 0.75),
    );

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      spacing: 1,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: AppTextStyle.micro.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
