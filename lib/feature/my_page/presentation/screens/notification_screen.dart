import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/enum/notification_status.dart';
import 'package:rentrella/core/routes/app_route.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/constants/app_size.dart';
import 'package:rentrella/core/utils/date_utils.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/core/widgets/empty_state.dart';
import 'package:rentrella/feature/my_page/bloc/notification_history/notification_history_bloc.dart';
import 'package:rentrella/feature/my_page/data/models/notification_model.dart';
import 'package:rentrella/feature/my_page/presentation/widgets/notification_card.dart';

/// 알림 목록 분류 탭
enum _Filter {
  all('전체'),
  unread('미확인'),
  rental('대여·반납'),
  service('서비스');

  const _Filter(this.label);

  final String label;

  bool matches(NotificationModel e) => switch (this) {
    all => true,
    unread => !e.read,
    rental =>
      e.status == NotificationStatus.returned ||
          e.status == NotificationStatus.overdue,
    service =>
      e.status == NotificationStatus.service ||
          e.status == NotificationStatus.inquiry,
  };
}

/// 탭 전환 애니메이션 시간
const _tabDuration = Duration(milliseconds: 220);

/// 알림 (홈 상단 종 버튼에서 진입)
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({
    super.key,
    this.focusId,
    this.focusLatest = false,
    this.focusMessage,
  });

  /// 푸시를 눌러 들어왔을 때 펼쳐 보여 줄 알림 번호
  final int? focusId;

  /// 알림 번호 없이 푸시로 들어왔을 때, 가장 최근 알림을 펼친다.
  final bool focusLatest;

  /// 푸시 본문. 있으면 같은 내용의 알림을 먼저 찾는다.
  final String? focusMessage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          NotificationHistoryBloc(notificationRepository: context.read())
            ..add(NotificationHistoryStarted(focusId: focusId)),
      child: _NotificationView(
        focusId: focusId,
        focusLatest: focusLatest,
        focusMessage: focusMessage,
      ),
    );
  }
}

class _NotificationView extends StatefulWidget {
  const _NotificationView({
    this.focusId,
    this.focusLatest = false,
    this.focusMessage,
  });

  final int? focusId;
  final bool focusLatest;
  final String? focusMessage;

  @override
  State<_NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<_NotificationView> {
  _Filter _filter = _Filter.all;

  /// 펼쳐 놓은 알림 id
  int? _expandedId;

  /// 푸시로 가리킨 알림을 이미 펼쳤는지
  bool _focused = false;

  @override
  void didUpdateWidget(_NotificationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusId != oldWidget.focusId ||
        widget.focusLatest != oldWidget.focusLatest ||
        widget.focusMessage != oldWidget.focusMessage) {
      _focused = false;
      _filter = _Filter.all;
      context.read<NotificationHistoryBloc>().add(
        NotificationHistoryStarted(focusId: widget.focusId),
      );
    }
  }

  /// 가리킨 알림이 목록에 들어오면 펼치고 읽음 처리한다. 한 페이지가 5개라 스크롤은 필요 없다.
  void _focusIfLoaded(NotificationHistoryState state) {
    if (_focused || state.status.isLoading) return;
    final int id;
    final focusId = widget.focusId;
    if (focusId != null) {
      id = focusId;
    } else if (widget.focusLatest && state.items.isNotEmpty) {
      // 푸시 본문과 같은 알림이 있으면 그것, 없으면 가장 최근 미확인 알림이다.
      final message = widget.focusMessage;
      final items = state.items;
      id = items
          .firstWhere(
            (e) => message != null && e.message == message,
            orElse: () =>
                items.firstWhere((e) => !e.read, orElse: () => items.first),
          )
          .id;
    } else {
      return;
    }
    if (!state.items.any((e) => e.id == id)) return;
    _focused = true;
    context.read<NotificationHistoryBloc>().add(NotificationHistoryOpened(id));
    setState(() {
      _filter = _Filter.all;
      _expandedId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<NotificationHistoryBloc>();
    final state = context.watch<NotificationHistoryBloc>().state;
    final items = state.items
        // 펼쳐서 읽음이 된 카드는 접기 전까지 "미확인" 목록에 남긴다.
        .where((e) => _filter.matches(e) || e.id == _expandedId)
        .toList();

    return BlocListener<NotificationHistoryBloc, NotificationHistoryState>(
      listener: (context, state) => _focusIfLoaded(state),
      child: BaseScaffold(
        backgroundColor: AppColors.surfaceSub,
        appBar: const AppBackBar(title: '알림 내역', emphasis: false),
        body: Column(
          crossAxisAlignment: .stretch,
          children: [
            Container(
              color: AppColors.white,
              padding: .symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s10,
              ),
              child: Row(
                spacing: AppSpacing.s8,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: '전체 알림 '),
                          TextSpan(
                            text: '${state.total}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          const TextSpan(text: '개'),
                        ],
                      ),
                      style: AppTextStyle.micro.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  _OutlineButton(
                    label: '모두 읽음',
                    onPressed: state.unread == 0
                        ? null
                        : () => bloc.add(
                            const NotificationHistoryReadAllRequested(),
                          ),
                  ),
                  _OutlineButton(
                    label: '읽은 알림 삭제',
                    onPressed: state.total == 0
                        ? null
                        : () => bloc.add(
                            const NotificationHistoryDeleteReadRequested(),
                          ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(bottom: BorderSide(color: AppColors.subL_4)),
              ),
              padding: .symmetric(horizontal: AppSpacing.s8),
              child: Stack(
                children: [
                  Row(
                    children: [
                      for (final filter in _Filter.values)
                        Expanded(
                          child: _Tab(
                            label: filter.label,
                            count: filter == _Filter.unread ? state.unread : 0,
                            selected: filter == _filter,
                            onPressed: () => setState(() => _filter = filter),
                          ),
                        ),
                    ],
                  ),
                  // 선택 표시 밑줄 — 탭을 바꾸면 그 자리로 미끄러져 간다.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedAlign(
                        duration: _tabDuration,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(
                          -1 + 2 * _filter.index / (_Filter.values.length - 1),
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: 1 / _Filter.values.length,
                          child: const ColoredBox(
                            color: AppColors.text,
                            child: SizedBox(height: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: _tabDuration,
                switchInCurve: Curves.easeOut,
                child: KeyedSubtree(
                  key: ValueKey(_filter),
                  child: state.total == 0
                      ? state.status.isLoading
                            ? const SizedBox.shrink()
                            : const EmptyState(
                                icon: AppIcon.bell,
                                title: '새로운 알림이 없어요',
                                description:
                                    '우산 대여·반납과 문의 답변 소식이\n생기면 여기에서 알려드릴게요.',
                              )
                      : items.isEmpty
                      ? Center(
                          child: Text(
                            state.status.isLoading ? '' : '알림이 없어요.',
                            style: AppTextStyle.caption.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.s16,
                            AppSpacing.s4,
                            AppSpacing.s16,
                            AppSpacing.s16,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final group = AppDateUtils.formatDayGroup(
                              item.date,
                            );
                            String groupOf(int i) =>
                                AppDateUtils.formatDayGroup(items[i].date);
                            final first =
                                index == 0 || groupOf(index - 1) != group;
                            final hasNext =
                                index + 1 < items.length &&
                                groupOf(index + 1) == group;
                            final expanded = _expandedId == item.id;
                            // 같은 날짜의 다음 카드가 이 카드 아래쪽을 덮는다.
                            // 펼친 카드는 가려지지 않도록 다음 카드와 간격을 둔다.
                            final tucked = hasNext && !expanded;

                            return Column(
                              crossAxisAlignment: .stretch,
                              children: [
                                if (first)
                                  Padding(
                                    padding: .symmetric(
                                      horizontal: AppSpacing.s4,
                                      vertical: AppSpacing.s10,
                                    ),
                                    child: Text(
                                      group,
                                      style: AppTextStyle.micro.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                TweenAnimationBuilder<double>(
                                  duration: _tabDuration,
                                  curve: Curves.easeOut,
                                  tween: Tween(
                                    end: tucked
                                        ? NotificationCard.overlap
                                        : (hasNext ? -AppSpacing.s8 : 0),
                                  ),
                                  builder: (context, overlap, child) =>
                                      _Tuck(overlap: overlap, child: child),
                                  child: NotificationCard(
                                    model: item,
                                    expanded: expanded,
                                    tucked: tucked,
                                    onOpenTarget: item.target == null
                                        ? null
                                        : () => context.pushNamed(
                                            AppRoutes.inquiry.name,
                                            queryParameters: item.target!.query,
                                          ),
                                    onPressed: () {
                                      if (!expanded) {
                                        context
                                            .read<NotificationHistoryBloc>()
                                            .add(
                                              NotificationHistoryOpened(
                                                item.id,
                                              ),
                                            );
                                      }
                                      setState(
                                        () => _expandedId = expanded
                                            ? null
                                            : item.id,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ),
            ),
            if (state.lastPage > 1)
              _Pager(
                page: state.page,
                lastPage: state.lastPage,
                onPrev: state.hasPrev
                    ? () => bloc.add(
                        NotificationHistoryPageChanged(state.page - 1),
                      )
                    : null,
                onNext: state.hasNext
                    ? () => bloc.add(
                        NotificationHistoryPageChanged(state.page + 1),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// 자식을 [overlap]만큼 낮은 높이로 자리 잡게 해, 다음 항목이 그만큼 위로 올라와 덮게 한다.
/// 음수면 그만큼 아래에 간격이 생긴다.
class _Tuck extends SingleChildRenderObjectWidget {
  const _Tuck({required this.overlap, super.child});

  final double overlap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTuck(overlap);

  @override
  void updateRenderObject(BuildContext context, _RenderTuck renderObject) {
    renderObject.overlap = overlap;
  }
}

class _RenderTuck extends RenderProxyBox {
  _RenderTuck(this._overlap);

  double _overlap;

  set overlap(double value) {
    if (value == _overlap) return;
    _overlap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, math.max(0, child.size.height - _overlap)),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(AppRadius.r8),
        side: const BorderSide(color: AppColors.subL_3),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: .symmetric(
            horizontal: AppSpacing.s10,
            vertical: AppSpacing.s6,
          ),
          child: Text(
            label,
            style: AppTextStyle.micro.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: onPressed == null ? AppColors.subL_2 : AppColors.subD_2,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onPressed,
  });

  final String label;

  /// 0보다 크면 이름 옆에 빨간 숫자로 표시
  final int count;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          // 아래 2는 선택 표시 밑줄 자리
          padding: EdgeInsets.only(
            top: AppSpacing.s12,
            bottom: AppSpacing.s12 + 2,
          ),
          child: Row(
            mainAxisAlignment: .center,
            spacing: 5,
            children: [
              AnimatedDefaultTextStyle(
                duration: _tabDuration,
                style: AppTextStyle.label.copyWith(
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? AppColors.text : AppColors.subL_1,
                ),
                child: Text(label),
              ),
              if (count > 0)
                Text(
                  '$count',
                  style: AppTextStyle.micro.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: AppColors.danger,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 이전·다음 페이지 이동
class _Pager extends StatelessWidget {
  const _Pager({
    required this.page,
    required this.lastPage,
    required this.onPrev,
    required this.onNext,
  });

  final int page;
  final int lastPage;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.subL_4)),
      ),
      padding: .symmetric(vertical: AppSpacing.s4),
      child: Row(
        mainAxisAlignment: .center,
        spacing: AppSpacing.s8,
        children: [
          IconButton(
            tooltip: '이전 페이지',
            onPressed: onPrev,
            icon: AppIcon.arrowBack.icon(
              size: AppSize.s16,
              color: onPrev == null ? AppColors.subL_2 : AppColors.text,
            ),
          ),
          Text(
            '$page / $lastPage',
            style: AppTextStyle.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: '다음 페이지',
            onPressed: onNext,
            icon: AppIcon.arrowForward.icon(
              size: AppSize.s16,
              color: onNext == null ? AppColors.subL_2 : AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
