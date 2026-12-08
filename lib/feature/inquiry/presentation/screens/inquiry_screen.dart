import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/constants/app_radius.dart';
import 'package:rentrella/core/theme/constants/app_spacing.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';
import 'package:rentrella/core/widgets/app_back_bar.dart';
import 'package:rentrella/core/widgets/base/base_scaffold.dart';
import 'package:rentrella/core/widgets/buttons/submit_button.dart';
import 'package:rentrella/feature/inquiry/bloc/inquiry_bloc.dart';
import 'package:rentrella/feature/inquiry/inquiry_type.dart';

/// 문의하기 (홈 · 마이페이지에서 진입)
class InquiryScreen extends StatelessWidget {
  const InquiryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InquiryBloc(inquiryRepository: context.read()),
      child: const _InquiryView(),
    );
  }
}

class _InquiryView extends StatelessWidget {
  const _InquiryView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<InquiryBloc>();
    final labelStyle = AppTextStyle.label.copyWith(fontWeight: FontWeight.w700);

    return BlocConsumer<InquiryBloc, InquiryState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.status == FormStatus.success) {
          messenger.showSnackBar(
            const SnackBar(content: Text('문의를 접수했어요. 확인 후 알림으로 답변드릴게요.')),
          );
          if (context.canPop()) context.pop();
        } else if (state.status == FormStatus.failure) {
          messenger.showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? '문의를 접수하지 못했어요.')),
          );
        }
      },
      builder: (context, state) {
        return BaseScaffold(
          backgroundColor: AppColors.white,
          appBar: const AppBackBar(title: '문의하기'),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s24,
                    AppSpacing.s20,
                    AppSpacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Text('문의 유형', style: labelStyle),
                      AppSpacing.s10.gapH,
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: [
                          for (final type in InquiryType.values)
                            _TypeChip(
                              label: type.label,
                              selected: state.type == type,
                              onPressed: () =>
                                  bloc.add(InquiryTypeChanged(type)),
                            ),
                        ],
                      ),
                      AppSpacing.s22.gapH,
                      Text('문의 내용', style: labelStyle),
                      AppSpacing.s10.gapH,
                      Container(
                        height: 220.r,
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          borderRadius: .circular(AppRadius.r12),
                          border: .all(color: AppColors.subL_3),
                        ),
                        padding: .symmetric(
                          horizontal: AppSpacing.s16,
                          vertical: AppSpacing.s14,
                        ),
                        child: TextField(
                          onChanged: (v) => bloc.add(InquiryContentChanged(v)),
                          expands: true,
                          maxLines: null,
                          textAlignVertical: .top,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(
                              AppPolicy.inquiryMaxLength,
                            ),
                          ],
                          style: AppTextStyle.label.copyWith(
                            fontWeight: FontWeight.w400,
                            height: 1.6,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: .zero,
                            border: InputBorder.none,
                            hintText: '문의할 내용을 입력해주세요.',
                            hintStyle: AppTextStyle.label.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 1.6,
                              color: AppColors.subL_1,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.s10.gapH,
                      Align(
                        alignment: .centerRight,
                        child: Text(
                          '${state.content.characters.length} / '
                          '${AppPolicy.inquiryMaxLength}',
                          style: AppTextStyle.micro.copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.subL_1,
                          ),
                        ),
                      ),
                    ],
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
                child: Column(
                  crossAxisAlignment: .stretch,
                  spacing: AppSpacing.s12,
                  children: [
                    Text(
                      '우산 대여, 반납, 서비스 이용 중 궁금한 내용을 남겨주세요.\n'
                      '확인 후 알림으로 답변드릴게요.',
                      style: AppTextStyle.caption.copyWith(
                        fontWeight: FontWeight.w400,
                        height: 1.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    SubmitButton(
                      title: '문의 제출하기',
                      onPressed: state.canSubmit
                          ? () => bloc.add(const InquirySubmitted())
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.text : AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.text : AppColors.subL_3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: .symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s8,
            ),
            child: Text(
              label,
              style: AppTextStyle.caption.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: selected ? AppColors.white : AppColors.subD_2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
