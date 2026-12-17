import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/theme/icon/app_icon.dart';
import 'package:rentrella/core/theme/shadow/app_shadow.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/feature/inquiry/bloc/inquiry_history/inquiry_history_bloc.dart';
import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';
import 'package:rentrella/feature/inquiry/presentation/widgets/inquiry_sheet.dart';

/// 문의·신고 내역 (홈 · 마이페이지에서 진입) — 내가 남긴 문의·분실 신고와 관리자 답변
class InquiryHistoryScreen extends StatelessWidget {
  const InquiryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InquiryHistoryBloc(
        inquiryRepository: context.read(),
        lossReportRepository: context.read(),
      )..add(const InquiryHistoryStarted()),
      child: const _InquiryHistoryView(),
    );
  }
}

enum _Filter {
  all('전체', AppColors.action),
  inquiry('문의', AppColors.textMuted),
  report('신고', AppColors.danger);

  const _Filter(this.label, this.countColor);

  final String label;
  final Color countColor;

  bool accepts(HistoryEntry item) => switch (this) {
    all => true,
    inquiry => item.isInquiry,
    report => !item.isInquiry,
  };
}

enum _Sort {
  newest('최신순'),
  oldest('오래된순'),
  pendingFirst('처리 중 먼저');

  const _Sort(this.label);

  final String label;

  int compare(HistoryEntry a, HistoryEntry b) {
    if (this == pendingFirst && a.done != b.done) return a.done ? 1 : -1;
    final byDate = b.createdAt.compareTo(a.createdAt);
    return this == oldest ? -byDate : byDate;
  }
}

class _InquiryHistoryView extends StatefulWidget {
  const _InquiryHistoryView();

  @override
  State<_InquiryHistoryView> createState() => _InquiryHistoryViewState();
}

class _InquiryHistoryViewState extends State<_InquiryHistoryView> {
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.newest;

  Future<void> _newInquiry() async {
    final bloc = context.read<InquiryHistoryBloc>();
    final submitted = await showInquirySheet(context);
    if (submitted) bloc.add(const InquiryHistoryStarted());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InquiryHistoryBloc>().state;
    final items = [
      for (final e in state.items)
        if (_filter.accepts(e)) e,
    ]..sort(_sort.compare);
    final counts = {
      _Filter.all: state.items.length,
      _Filter.inquiry: state.inquiryCount,
      _Filter.report: state.reportCount,
    };

    return BlocListener<InquiryHistoryBloc, InquiryHistoryState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
      listener: (context, state) =>
          AppToast.show(context, state.errorMessage!, type: AppToastType.error),
      child: BaseScaffold(
        backgroundColor: AppColors.white,
        appBar: const AppBackBar(title: '문의·신고 내역'),
        body: Column(
          children: [
            if (state.items.isNotEmpty) ...[
              Padding(
                padding: .fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s10,
                  AppSpacing.s8,
                  AppSpacing.s10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _Summary(
                        total: state.items.length,
                        pending: state.pendingCount,
                      ),
                    ),
                    _SortButton(
                      value: _sort,
                      onSelected: (sort) => setState(() => _sort = sort),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.subL_4)),
                ),
                padding: .symmetric(horizontal: AppSpacing.s8),
                child: Row(
                  children: [
                    for (final filter in _Filter.values)
                      Expanded(
                        child: _Tab(
                          label: filter.label,
                          count: counts[filter]!,
                          countColor: filter.countColor,
                          selected: filter == _filter,
                          onPressed: () => setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (state.items.isEmpty)
              const Divider(height: 1, thickness: 1, color: AppColors.subL_4),
            Expanded(
              child: ColoredBox(
                color: AppColors.surfaceSub,
                child: state.items.isEmpty
                    ? _Empty(loading: state.status.isLoading)
                    : items.isEmpty
                    ? Center(
                        child: Text(
                          '${_filter.label} 내역이 없어요.',
                          style: AppTextStyle.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          AppSpacing.s14,
                          AppSpacing.s16,
                          AppSpacing.s14,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => AppSpacing.s10.gapH,
                        itemBuilder: (context, i) => _HistoryCard(
                          key: ValueKey((items[i].kind, items[i].id)),
                          entry: items[i],
                        ),
                      ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.subL_4)),
              ),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s14,
                AppSpacing.s20,
                AppSpacing.s28,
              ),
              child: SubmitButton.small(
                title: '새 문의하기',
                onPressed: _newInquiry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.countColor,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final int count;
  final Color countColor;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: .symmetric(vertical: AppSpacing.s12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 2,
                color: selected ? AppColors.text : Colors.transparent,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: .center,
            spacing: 5,
            children: [
              Text(
                label,
                style: AppTextStyle.label.copyWith(
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? AppColors.text : AppColors.subL_1,
                ),
              ),
              Text(
                '$count',
                style: AppTextStyle.micro.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: countColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) return const SizedBox.shrink();
    return Center(
      child: Column(
        mainAxisSize: .min,
        spacing: AppSpacing.s10,
        children: [
          Container(
            padding: .all(AppSpacing.s16),
            decoration: const BoxDecoration(
              shape: .circle,
              color: AppColors.chipBlue,
            ),
            child: AppIcon.bubbleChat.icon(size: 28.r),
          ),
          Text(
            '아직 문의·신고한 내역이 없어요',
            style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '궁금한 점이 있거나 물건을 잃어버렸다면\n언제든 남겨 주세요.',
            textAlign: .center,
            style: AppTextStyle.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 내역 카드. 누르면 내용 전체와 관리자 답변(신고는 처리 메모)이 펼쳐진다.
class _HistoryCard extends StatefulWidget {
  const _HistoryCard({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  static final _format = DateFormat('yyyy-MM-dd HH:mm');

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final reply = entry.reply;
    final replyTitle = entry.isInquiry ? '관리자 답변' : '관리자 처리 메모';
    final dateStyle = AppTextStyle.micro.copyWith(
      fontWeight: FontWeight.w400,
      fontSize: 11.sp,
    );

    return Semantics(
      button: true,
      expanded: _expanded,
      child: Material(
        color: AppColors.white,
        borderRadius: .circular(AppRadius.r12),
        child: InkWell(
          borderRadius: .circular(AppRadius.r12),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: .circular(AppRadius.r12),
              border: .all(
                color: _expanded
                    ? AppColors.answerBorder
                    : AppColors.cardBorder,
              ),
              boxShadow: const [AppShadow.soft],
            ),
            padding: .symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s14,
            ),
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: AppSpacing.s10,
              children: [
                Row(
                  spacing: AppSpacing.s10,
                  children: [
                    Expanded(child: _KindLabel(kind: entry.kind)),
                    _StatusBadge(status: entry.status),
                    (_expanded ? AppIcon.dropArrowUp : AppIcon.dropArrowDown)
                        .icon(size: 18.r, color: AppColors.subL_2),
                  ],
                ),
                Text(
                  entry.content,
                  maxLines: _expanded ? null : 2,
                  overflow: _expanded ? null : TextOverflow.ellipsis,
                  style: AppTextStyle.label.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.6,
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.s10,
                  children: [
                    Text(
                      '접수 ${_format.format(entry.createdAt)}',
                      style: dateStyle.copyWith(color: AppColors.subL_1),
                    ),
                    if (entry.completedAt != null)
                      Text(
                        '완료 ${_format.format(entry.completedAt!)}',
                        style: dateStyle.copyWith(color: AppColors.g_2),
                      ),
                  ],
                ),
                if (_expanded && reply != null)
                  _ReplyBox(
                    title: replyTitle,
                    content: reply,
                    repliedAt: entry.repliedAt,
                  )
                else if (_expanded && !entry.done)
                  _PendingBox(
                    message: entry.isInquiry
                        ? '아직 답변을 준비하고 있어요. 처리되면 알림으로 알려드릴게요.'
                        : '아직 신고를 처리하고 있어요.',
                  )
                else if (!_expanded && reply != null)
                  Text(
                    '↳ $replyTitle${entry.isInquiry ? '이' : '가'} 있어요',
                    style: AppTextStyle.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.action,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.total, required this.pending});

  final int total;
  final int pending;

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.w700);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: '전체 '),
          TextSpan(
            text: '$total',
            style: bold.copyWith(color: AppColors.text),
          ),
          const TextSpan(text: '건 · 처리 중 '),
          TextSpan(
            text: '$pending',
            style: bold.copyWith(color: AppColors.pending),
          ),
          const TextSpan(text: '건'),
        ],
      ),
      style: AppTextStyle.micro.copyWith(
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onSelected});

  final _Sort value;
  final ValueChanged<_Sort> onSelected;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.micro.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.subD_2,
    );
    return PopupMenuButton<_Sort>(
      tooltip: '정렬 바꾸기',
      initialValue: value,
      onSelected: onSelected,
      color: AppColors.white,
      position: .under,
      itemBuilder: (context) => [
        for (final sort in _Sort.values)
          PopupMenuItem(
            value: sort,
            child: Text(sort.label, style: style),
          ),
      ],
      child: Padding(
        padding: .symmetric(horizontal: AppSpacing.s8, vertical: 4.r),
        child: Row(
          mainAxisSize: .min,
          spacing: 4.r,
          children: [
            Text(value.label, style: style),
            AppIcon.dropArrowDown.icon(size: 14.r, color: AppColors.subD_2),
          ],
        ),
      ),
    );
  }
}

/// 카드 왼쪽 위의 종류 표시 (아이콘 + 글자)
class _KindLabel extends StatelessWidget {
  const _KindLabel({required this.kind});

  final HistoryKind kind;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (kind) {
      HistoryKind.inquiry => (AppIcon.bubbleChat, '문의'),
      HistoryKind.umbrellaLoss => (AppIcon.alertOutline, '분실 신고 · 우산'),
      HistoryKind.keyLoss => (AppIcon.alertOutline, '분실 신고 · 열쇠'),
    };
    final inquiry = kind == HistoryKind.inquiry;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Container(
          width: 26.r,
          height: 26.r,
          alignment: .center,
          decoration: BoxDecoration(
            color: inquiry ? AppColors.subL_4 : AppColors.r_3,
            borderRadius: .circular(8.r),
          ),
          child: icon.icon(
            size: 13.r,
            color: inquiry ? AppColors.subD_2 : AppColors.danger,
          ),
        ),
        Flexible(
          child: Text(
            label,
            style: AppTextStyle.caption.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final HistoryStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      HistoryStatus.received => (AppColors.chipBlue, AppColors.action),
      HistoryStatus.inProgress => (AppColors.pendingSoft, AppColors.pending),
      HistoryStatus.done => (AppColors.g_3, AppColors.g_2),
    };
    return Container(
      padding: .symmetric(horizontal: 7.r, vertical: AppSpacing.s2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: .circular(18.r),
      ),
      child: Text(
        status.label,
        style: AppTextStyle.micro.copyWith(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

class _ReplyBox extends StatelessWidget {
  const _ReplyBox({required this.title, required this.content, this.repliedAt});

  final String title;
  final String content;
  final DateTime? repliedAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 14.r, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.answerBox,
        borderRadius: .circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 6.r,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyle.micro.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.action,
                ),
              ),
              if (repliedAt != null)
                Text(
                  DateFormat('yyyy-MM-dd HH:mm').format(repliedAt!),
                  style: AppTextStyle.micro.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          Text(
            content,
            style: AppTextStyle.caption.copyWith(
              fontWeight: FontWeight.w400,
              height: 1.6,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingBox extends StatelessWidget {
  const _PendingBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 14.r, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSub,
        borderRadius: .circular(10.r),
      ),
      child: Text(
        message,
        style: AppTextStyle.micro.copyWith(
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
