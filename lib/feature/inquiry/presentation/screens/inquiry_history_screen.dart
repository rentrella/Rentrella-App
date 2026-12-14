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
import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';
import 'package:rentrella/feature/inquiry/presentation/widgets/inquiry_sheet.dart';

/// 문의 내역 (홈 · 마이페이지에서 진입) — 내가 남긴 문의와 관리자 답변
class InquiryHistoryScreen extends StatelessWidget {
  const InquiryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          InquiryHistoryBloc(inquiryRepository: context.read())
            ..add(const InquiryHistoryStarted()),
      child: const _InquiryHistoryView(),
    );
  }
}

enum _Filter {
  all('전체', AppColors.action),
  pending('처리 중', AppColors.pending),
  completed('처리 완료', AppColors.g_2);

  const _Filter(this.label, this.countColor);

  final String label;
  final Color countColor;

  bool accepts(InquiryModel item) => switch (this) {
    all => true,
    pending => !item.completed,
    completed => item.completed,
  };
}

class _InquiryHistoryView extends StatefulWidget {
  const _InquiryHistoryView();

  @override
  State<_InquiryHistoryView> createState() => _InquiryHistoryViewState();
}

class _InquiryHistoryViewState extends State<_InquiryHistoryView> {
  _Filter _filter = _Filter.all;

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
    ];
    final counts = {
      _Filter.all: state.items.length,
      _Filter.pending: state.pendingCount,
      _Filter.completed: state.completedCount,
    };

    return BlocListener<InquiryHistoryBloc, InquiryHistoryState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
      listener: (context, state) =>
          AppToast.show(context, state.errorMessage!, type: AppToastType.error),
      child: BaseScaffold(
        backgroundColor: AppColors.white,
        appBar: const AppBackBar(title: '문의 내역'),
        body: Column(
          children: [
            if (state.items.isNotEmpty) ...[
              Padding(
                padding: .symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s10,
                ),
                child: Align(
                  alignment: .centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: '전체 문의 '),
                        TextSpan(
                          text: '${state.items.length}',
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
            Expanded(
              child: ColoredBox(
                color: AppColors.surfaceSub,
                child: state.items.isEmpty
                    ? _Empty(loading: state.status.isLoading)
                    : items.isEmpty
                    ? Center(
                        child: Text(
                          '${_filter.label} 문의가 없어요.',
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
                        itemBuilder: (context, i) => _InquiryCard(
                          key: ValueKey(items[i].id),
                          model: items[i],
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
            '아직 문의한 내용이 없어요',
            style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '궁금한 점이 있다면 언제든 남겨 주세요.',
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

/// 문의 카드. 누르면 내용 전체와 관리자 답변이 펼쳐진다.
class _InquiryCard extends StatefulWidget {
  const _InquiryCard({super.key, required this.model});

  final InquiryModel model;

  @override
  State<_InquiryCard> createState() => _InquiryCardState();
}

class _InquiryCardState extends State<_InquiryCard> {
  static final _format = DateFormat('yyyy-MM-dd HH:mm');

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final completed = model.completed;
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
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    _StatusBadge(completed: completed),
                    (_expanded ? AppIcon.dropArrowUp : AppIcon.dropArrowDown)
                        .icon(size: 18.r, color: AppColors.subL_2),
                  ],
                ),
                Text(
                  model.content,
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
                      '접수 ${_format.format(model.createdAt)}',
                      style: dateStyle.copyWith(color: AppColors.subL_1),
                    ),
                    if (model.completedAt != null)
                      Text(
                        '완료 ${_format.format(model.completedAt!)}',
                        style: dateStyle.copyWith(color: AppColors.g_2),
                      ),
                  ],
                ),
                if (_expanded && model.hasAnswer)
                  _AnswerBox(model: model)
                else if (_expanded && !completed)
                  const _PendingBox()
                else if (!_expanded && model.hasAnswer)
                  Text(
                    '↳ 관리자 답변이 있어요',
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 7.r, vertical: AppSpacing.s2),
      decoration: BoxDecoration(
        color: completed ? AppColors.g_3 : AppColors.pendingSoft,
        borderRadius: .circular(18.r),
      ),
      child: Text(
        completed ? '처리 완료' : '처리 중',
        style: AppTextStyle.micro.copyWith(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: completed ? AppColors.g_2 : AppColors.pending,
        ),
      ),
    );
  }
}

class _AnswerBox extends StatelessWidget {
  const _AnswerBox({required this.model});

  final InquiryModel model;

  @override
  Widget build(BuildContext context) {
    final answeredAt = model.answeredAt ?? model.completedAt;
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
                '관리자 답변',
                style: AppTextStyle.micro.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.action,
                ),
              ),
              if (answeredAt != null)
                Text(
                  DateFormat('yyyy-MM-dd HH:mm').format(answeredAt),
                  style: AppTextStyle.micro.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          Text(
            model.answer!,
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
  const _PendingBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 14.r, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSub,
        borderRadius: .circular(10.r),
      ),
      child: Text(
        '아직 답변을 준비하고 있어요. 처리되면 알림으로 알려드릴게요.',
        style: AppTextStyle.micro.copyWith(
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
